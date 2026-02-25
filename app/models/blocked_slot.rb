class BlockedSlot < ApplicationRecord
  belongs_to :user

  validates :start_at, presence: true
  validates :end_at, presence: true

  scope :active_on, ->(date) {
    where("start_at::date = ? OR (start_at::date <= ? AND end_at::date >= ?)", date, date, date)
  }
end
