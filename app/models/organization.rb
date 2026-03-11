class Organization < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  enum :organization_type, { particular: 0, clinic: 1 }

  has_many :users, dependent: :nullify
  has_many :services, dependent: :destroy
  has_many :appointments, dependent: :destroy

  validates :name, presence: true, uniqueness: true

  scope :active, -> { where(active: true) }
  scope :clinics, -> { where(organization_type: :clinic) }
  scope :particulars, -> { where(organization_type: :particular) }

  def self.create_particular_for(user)
    create!(
      name: "#{user.full_name} - Consulta Particular",
      email: user.email,
      organization_type: :particular,
      city: "No especificada",
      country: "Chile"
    )
  end
end
