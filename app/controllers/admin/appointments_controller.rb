class Admin::AppointmentsController < Admin::BaseController
  def index
    @appointments = Appointment.includes(:professional, :patient, :service).order(start_at: :desc)
    @appointments = @appointments.where(status: params[:status]) if params[:status].present?
    @pagy, @appointments = pagy(@appointments)
  end
end
