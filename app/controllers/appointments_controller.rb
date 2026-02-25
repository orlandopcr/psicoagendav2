class AppointmentsController < ApplicationController
  before_action :set_appointment, only: [:show, :confirm, :reject, :cancel, :complete]

  def index
    if current_user.professional? || current_user.org_admin?
      @appointments = current_user.professional_appointments
    else
      @appointments = current_user.patient_appointments
    end

    @appointments = @appointments.includes(:professional, :patient, :service)

    case params[:filter]
    when "today" then @appointments = @appointments.today
    when "upcoming" then @appointments = @appointments.upcoming
    when "pending" then @appointments = @appointments.pending
    when "confirmed" then @appointments = @appointments.confirmed
    when "past" then @appointments = @appointments.past
    else @appointments = @appointments.order(start_at: :desc)
    end

    @pagy, @appointments = pagy(@appointments, items: 15)
  end

  def show
  end

  def new
    @appointment = Appointment.new
    @professionals = User.where(role: [:professional, :org_admin]).active
    if params[:professional_id]
      @professional = User.find(params[:professional_id])
      @services = @professional.services.active
    end
  end

  def create
    service = Service.find(params.dig(:appointment, :service_id) || params[:service_id])
    professional = User.find(params.dig(:appointment, :professional_id) || params[:professional_id])
    start_at = Time.zone.parse(params.dig(:appointment, :start_at) || params[:start_at])

    @appointment = Appointment.new(
      professional: professional,
      patient: current_user,
      service: service,
      organization: professional.organization,
      start_at: start_at,
      end_at: start_at + service.duration_minutes.minutes,
      patient_notes: params.dig(:appointment, :patient_notes),
      meeting_url: service.meeting_url
    )

    if @appointment.save
      sync_google_calendar(@appointment) if professional.google_calendar_connected?
      redirect_to appointment_path(@appointment), notice: "Cita solicitada exitosamente. El profesional la confirmará pronto."
    else
      @professionals = User.where(role: [:professional, :org_admin]).active
      @services = professional.services.active
      render :new, status: :unprocessable_entity
    end
  end

  def confirm
    if @appointment.can_confirm? && authorized_professional?
      @appointment.confirmed!
      sync_google_calendar(@appointment) if @appointment.professional.google_calendar_connected?
      redirect_to @appointment, notice: "Cita confirmada exitosamente"
    else
      redirect_to @appointment, alert: "No se puede confirmar esta cita"
    end
  end

  def reject
    if @appointment.can_reject? && authorized_professional?
      @appointment.rejected!
      redirect_to professional_dashboard_path, notice: "Cita rechazada"
    else
      redirect_to @appointment, alert: "No se puede rechazar esta cita"
    end
  end

  def cancel
    if @appointment.can_cancel?
      @appointment.update!(status: :cancelled, cancellation_reason: params[:reason])
      delete_google_calendar_event(@appointment)
      redirect_to appointments_path, notice: "Cita cancelada"
    else
      redirect_to @appointment, alert: "No se puede cancelar esta cita"
    end
  end

  def complete
    if @appointment.can_complete? && authorized_professional?
      @appointment.completed!
      redirect_to @appointment, notice: "Cita marcada como completada"
    else
      redirect_to @appointment, alert: "No se puede completar esta cita"
    end
  end

  def available_slots
    professional = User.find(params[:professional_id])
    service = Service.find(params[:service_id])
    date = Date.parse(params[:date])

    slots = SlotGeneratorService.new(
      professional: professional,
      date: date,
      service: service
    ).call

    render json: slots
  end

  def professional_services
    professional = User.find(params[:professional_id])
    services = professional.services.active.map do |s|
      { id: s.id, name: s.name, duration: s.formatted_duration, price: s.formatted_price }
    end
    render json: services
  end

  private

  def set_appointment
    @appointment = Appointment.includes(:professional, :patient, :service).find(params[:id])
  end

  def authorized_professional?
    current_user == @appointment.professional || current_user.admin?
  end

  def sync_google_calendar(appointment)
    GoogleCalendarService.new(appointment.professional).create_event(appointment)
  rescue => e
    Rails.logger.error "Google Calendar sync error: #{e.message}"
  end

  def delete_google_calendar_event(appointment)
    return unless appointment.professional.google_calendar_connected?
    GoogleCalendarService.new(appointment.professional).delete_event(appointment)
  rescue => e
    Rails.logger.error "Google Calendar delete error: #{e.message}"
  end
end
