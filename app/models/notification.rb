class Notification < ApplicationRecord
  belongs_to :user
  belongs_to :appointment, optional: true

  validates :title, presence: true

  scope :unread, -> { where(read: false) }
  scope :recent, -> { order(created_at: :desc).limit(20) }

  def mark_as_read!
    update!(read: true, read_at: Time.current)
  end
end
