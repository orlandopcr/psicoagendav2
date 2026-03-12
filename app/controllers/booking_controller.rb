class BookingController < ApplicationController
  skip_before_action :authenticate_user!

  def professionals
    @professionals = User.where(role: [:professional, :org_admin]).active.includes(:organization, :services)
    @professionals = @professionals.where("first_name ILIKE :q OR last_name ILIKE :q", q: "%#{params[:q]}%") if params[:q].present?
    @professionals = @professionals.where(specialty: params[:specialty]) if params[:specialty].present?
    @professionals = @professionals.order(:first_name)
  end

  def show_professional
    @professional = User.find(params[:id])
    @services = @professional.services.active.order(:name)

    if params[:service_id].present?
      @selected_service = @services.find_by(id: params[:service_id])
    end
    @selected_service ||= @services.first

    @date = params[:date].present? ? Date.parse(params[:date]) : Date.current
    @date = Date.current if @date < Date.current

    @week_dates = (@date.beginning_of_week..@date.end_of_week).to_a

    if @selected_service
      @slots = SlotGeneratorService.new(
        professional: @professional,
        date: @date,
        service: @selected_service
      ).call
    else
      @slots = []
    end
  end

  def new_guest_booking
    @professional = User.find(params[:id])
    @service = @professional.services.active.find(params[:service_id])
    @start_at = Time.zone.parse(params[:start_at])
    @end_at = @start_at + @service.duration_minutes.minutes
  end

  def create_guest_booking
    @professional = User.find(params[:id])
    @service = @professional.services.active.find(params[:service_id])
    @start_at = Time.zone.parse(params[:start_at])
    @end_at = @start_at + @service.duration_minutes.minutes

    guest = find_or_create_guest(
      email: params[:email],
      first_name: params[:first_name],
      last_name: params[:last_name],
      phone: params[:phone]
    )

    unless guest.persisted?
      flash.now[:alert] = guest.errors.full_messages.join(", ")
      render :new_guest_booking, status: :unprocessable_entity and return
    end

    appointment = Appointment.new(
      professional: @professional,
      patient: guest,
      service: @service,
      organization: @professional.organization,
      start_at: @start_at,
      end_at: @end_at,
      patient_notes: params[:notes]
    )

    if appointment.save
      AppointmentMailer.guest_booking_received(appointment).deliver_later
      redirect_to booking_professional_path(@professional),
        notice: "¡Solicitud enviada! Recibirás una confirmación en #{guest.email}"
    else
      flash.now[:alert] = appointment.errors.full_messages.join(", ")
      render :new_guest_booking, status: :unprocessable_entity
    end
  end

  private

  def find_or_create_guest(email:, first_name:, last_name:, phone: nil)
    email = email.to_s.downcase.strip
    user = User.find_by(email: email)
    return user if user

    user = User.new(
      email: email,
      first_name: first_name,
      last_name: last_name,
      phone: phone,
      password: Devise.friendly_token[0, 20],
      role: :patient,
      approved: true
    )
    user.skip_confirmation!
    user.save
    user
  end
end
