class Admin::DashboardController < Admin::BaseController
  def index
    @stats = {
      total_users: User.count,
      total_professionals: User.where(role: [:professional, :org_admin]).count,
      total_patients: User.patient.count,
      total_organizations: Organization.count,
      total_appointments: Appointment.count,
      appointments_this_week: Appointment.this_week.count,
      active_appointments: Appointment.active.count,
      pending_appointments: Appointment.pending.count
    }

    @recent_users = User.order(created_at: :desc).limit(5)
    @recent_appointments = Appointment.includes(:professional, :patient, :service).order(created_at: :desc).limit(5)
  end
end
