class DashboardController < ApplicationController
  def professional
    unless current_user.professional? || current_user.org_admin? || current_user.admin?
      redirect_to patient_dashboard_path and return
    end

    @today_appointments = current_user.professional_appointments
                                       .today
                                       .includes(:patient, :service)
                                       .where(status: [:confirmed, :pending])
                                       .order(:start_at)

    @pending_appointments = current_user.professional_appointments
                                         .pending
                                         .includes(:patient, :service)
                                         .order(:start_at)
                                         .limit(10)

    @upcoming_appointments = current_user.professional_appointments
                                          .upcoming
                                          .where(status: [:confirmed])
                                          .includes(:patient, :service)
                                          .where("start_at > ?", Time.current.end_of_day)
                                          .limit(5)

    this_week = current_user.professional_appointments.this_week
    @weekly_stats = {
      total: this_week.count,
      confirmed: this_week.confirmed.count,
      completed: this_week.completed.count,
      cancelled: this_week.cancelled.count
    }
  end

  def patient
    unless current_user.patient?
      redirect_to professional_dashboard_path and return if current_user.professional? || current_user.org_admin?
    end

    @upcoming_appointments = current_user.patient_appointments
                                          .upcoming
                                          .where(status: [:pending, :confirmed])
                                          .includes(:professional, :service)
                                          .limit(10)

    @past_appointments = current_user.patient_appointments
                                      .past
                                      .includes(:professional, :service)
                                      .limit(5)
  end
end
