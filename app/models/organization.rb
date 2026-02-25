class Organization < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  has_many :professionals, -> { where(role: [:professional, :org_admin]) }, class_name: "User"
  has_many :services, dependent: :destroy
  has_many :appointments, dependent: :destroy

  validates :name, presence: true, uniqueness: true

  scope :active, -> { where(active: true) }
end
