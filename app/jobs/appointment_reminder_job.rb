class AppointmentReminderJob < ApplicationJob
  queue_as :default

  def perform
    # Enviar recordatorio para citas de mañana
    tomorrow = Date.tomorrow
    appointments = Appointment.confirmed
                              .where(start_at: tomorrow.beginning_of_day..tomorrow.end_of_day)
                              .includes(:professional, :patient, :service)

    appointments.find_each do |appointment|
      AppointmentMailer.appointment_reminder(appointment).deliver_later
    end

    Rails.logger.info "Sent #{appointments.count} appointment reminders for #{tomorrow}"
  end
end
