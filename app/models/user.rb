class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :confirmable, :trackable,
         :omniauthable, omniauth_providers: [:google_oauth2]

  belongs_to :organization, optional: true
  has_many :services, dependent: :destroy
  has_many :availabilities, dependent: :destroy
  has_many :blocked_slots, dependent: :destroy
  has_many :professional_appointments, class_name: "Appointment", foreign_key: :professional_id, dependent: :destroy
  has_many :patient_appointments, class_name: "Appointment", foreign_key: :patient_id, dependent: :destroy
  has_many :notifications, dependent: :destroy

  enum role: { patient: 0, professional: 1, org_admin: 2, admin: 3 }

  validates :first_name, presence: true
  validates :last_name, presence: true

  scope :active, -> { where(active: true) }

  def full_name
    "#{first_name} #{last_name}"
  end

  def initials
    "#{first_name&.first}#{last_name&.first}".upcase
  end

  def google_calendar_connected?
    google_access_token.present? && google_refresh_token.present?
  end

  def unread_notifications_count
    notifications.unread.count
  end

  def self.from_omniauth(auth)
    user = find_by(email: auth.info.email)
    return nil unless user

    user.update(
      google_uid: auth.uid,
      google_access_token: auth.credentials.token,
      google_refresh_token: auth.credentials.refresh_token || user.google_refresh_token,
      google_token_expires_at: Time.at(auth.credentials.expires_at)
    )
    user
  end

  protected

  def password_required?
    super && google_uid.blank?
  end
end
