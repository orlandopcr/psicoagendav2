class Service < ApplicationRecord
  belongs_to :organization, optional: true
  belongs_to :user

  has_many :appointments, dependent: :restrict_with_error

  validates :name, presence: true
  validates :duration_minutes, presence: true, numericality: { greater_than: 0 }

  scope :active, -> { where(active: true) }

  def formatted_duration
    if duration_minutes >= 60
      hours = duration_minutes / 60
      mins = duration_minutes % 60
      mins > 0 ? "#{hours}h #{mins}min" : "#{hours}h"
    else
      "#{duration_minutes} min"
    end
  end

  def formatted_price
    return "Gratis" if price.blank? || price.zero?

    if currency == "CLP"
      "$#{price.to_i.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1.').reverse}"
    else
      "$#{price} #{currency}"
    end
  end
end
