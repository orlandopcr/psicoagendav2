class Appointment < ApplicationRecord
  belongs_to :professional, class_name: "User"
  belongs_to :patient, class_name: "User"
  belongs_to :service
  belongs_to :organization

  enum status: { pending: 0, confirmed: 1, rejected: 2, cancelled: 3, completed: 4, no_show: 5 }

  validates :start_at, presence: true
  validates :end_at, presence: true
  validate :no_overlapping_appointments, on: :create
  validate :start_in_future, on: :create

  before_create :set_meeting_url
  after_create :send_new_appointment_notifications
  after_update :send_status_notifications

  scope :upcoming, -> { where("start_at > ?", Time.current).order(:start_at) }
  scope :past, -> { where("start_at < ?", Time.current).order(start_at: :desc) }
  scope :today, -> { where(start_at: Time.current.beginning_of_day..Time.current.end_of_day) }
  scope :this_week, -> { where(start_at: Time.current.beginning_of_week..Time.current.end_of_week) }
  scope :active, -> { where(status: [:pending, :confirmed]) }

  def can_confirm?
    pending?
  end

  def can_reject?
    pending?
  end

  def can_cancel?
    (pending? || confirmed?) && start_at > 2.hours.from_now
  end

  def can_complete?
    confirmed? && start_at <= Time.current
  end

  def status_text
    {
      "pending" => "Pendiente",
      "confirmed" => "Confirmada",
      "rejected" => "Rechazada",
      "cancelled" => "Cancelada",
      "completed" => "Completada",
      "no_show" => "No asistió"
    }[status]
  end

  def status_badge_class
    {
      "pending" => "bg-yellow-100 text-yellow-800",
      "confirmed" => "bg-green-100 text-green-800",
      "rejected" => "bg-red-100 text-red-800",
      "cancelled" => "bg-gray-100 text-gray-800",
      "completed" => "bg-blue-100 text-blue-800",
      "no_show" => "bg-orange-100 text-orange-800"
    }[status]
  end

  private

  def no_overlapping_appointments
    return unless professional && start_at && end_at

    overlapping = Appointment.where(professional: professional)
                             .where(status: [:pending, :confirmed])
                             .where("start_at < ? AND end_at > ?", end_at, start_at)

    if overlapping.exists?
      errors.add(:base, "Ya existe una cita en ese horario")
    end
  end

  def start_in_future
    return unless start_at
    if start_at <= Time.current
      errors.add(:start_at, "debe ser en el futuro")
    end
  end

  def set_meeting_url
    self.meeting_url ||= service&.meeting_url
  end

  def send_new_appointment_notifications
    AppointmentMailer.new_appointment_request(self).deliver_later

    Notification.create!(
      user: professional,
      appointment: self,
      title: "Nueva solicitud de cita",
      body: "#{patient.full_name} solicita una cita para #{service.name} el #{I18n.l(start_at, format: :short)}",
      notification_type: "new_appointment"
    )
  end

  def send_status_notifications
    return unless saved_change_to_status?

    case status
    when "confirmed"
      AppointmentMailer.appointment_confirmed(self).deliver_later
      Notification.create!(
        user: patient,
        appointment: self,
        title: "Cita confirmada",
        body: "Tu cita con #{professional.full_name} ha sido confirmada para #{I18n.l(start_at, format: :short)}",
        notification_type: "appointment_confirmed"
      )
    when "rejected"
      AppointmentMailer.appointment_rejected(self).deliver_later
      Notification.create!(
        user: patient,
        appointment: self,
        title: "Cita rechazada",
        body: "Tu solicitud de cita con #{professional.full_name} no fue aceptada",
        notification_type: "appointment_rejected"
      )
    when "cancelled"
      AppointmentMailer.appointment_cancelled(self).deliver_later
      [patient, professional].each do |user|
        Notification.create!(
          user: user,
          appointment: self,
          title: "Cita cancelada",
          body: "La cita de #{service.name} para #{I18n.l(start_at, format: :short)} ha sido cancelada",
          notification_type: "appointment_cancelled"
        )
      end
    end
  end
end
