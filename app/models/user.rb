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

  before_create :auto_approve_patient

  private

  def auto_approve_patient
    self.approved = true if patient?
  end

  public

  scope :active, -> { where(active: true) }
  scope :pending_approval, -> { where(approved: false) }
  scope :approved, -> { where(approved: true) }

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

  def self.from_omniauth(auth, role: "patient")
    user = find_by(email: auth.info.email)

    if user
      user.update(
        google_uid: auth.uid,
        google_access_token: auth.credentials.token,
        google_refresh_token: auth.credentials.refresh_token.presence || user.google_refresh_token
      )
      return [user, false]
    end

    role = "patient" unless %w[patient professional].include?(role.to_s)
    new_user = new(
      email: auth.info.email,
      first_name: auth.info.first_name || auth.info.name&.split(" ")&.first,
      last_name: auth.info.last_name || auth.info.name&.split(" ")&.last,
      google_uid: auth.uid,
      google_access_token: auth.credentials.token,
      google_refresh_token: auth.credentials.refresh_token,
      password: Devise.friendly_token[0, 20],
      role: role,
      approved: role == "patient"
    )
    new_user.skip_confirmation!
    new_user.save
    [new_user, new_user.persisted?]
  end

  def approved?
    approved
  end

  def approve!
    update!(approved: true, approved_at: Time.current)
  end

  def reject!
    update!(approved: false, approved_at: nil)
  end

  def active_for_authentication?
    super && (patient? || admin? || approved?)
  end

  def inactive_message
    patient? || approved? || admin? ? super : :not_approved
  end

  protected

  def password_required?
    super && google_uid.blank?
  end
end
