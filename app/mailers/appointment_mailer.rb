class AppointmentMailer < ApplicationMailer
  def new_appointment_request(appointment)
    setup_vars(appointment)
    mail(to: @professional.email, subject: "📅 Nueva solicitud de cita - #{@patient.full_name}")
  end

  def appointment_confirmed(appointment)
    setup_vars(appointment)
    mail(to: @patient.email, subject: "✅ Tu cita ha sido confirmada")
  end

  def appointment_rejected(appointment)
    setup_vars(appointment)
    mail(to: @patient.email, subject: "Cita no disponible")
  end

  def appointment_cancelled(appointment)
    setup_vars(appointment)
    recipients = [@patient.email, @professional.email].uniq
    mail(to: recipients, subject: "Cita cancelada - #{@service.name}")
  end

  def appointment_reminder(appointment)
    setup_vars(appointment)
    mail(to: @patient.email, subject: "🔔 Recordatorio: Cita mañana con #{@professional.full_name}")
  end

  def guest_booking_received(appointment)
    setup_vars(appointment)
    mail(to: @patient.email, subject: "📅 Solicitud de cita recibida - #{@professional.full_name}")
  end

  private

  def setup_vars(appointment)
    @appointment = appointment
    @professional = appointment.professional
    @patient = appointment.patient
    @service = appointment.service
  end
end
