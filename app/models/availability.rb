class Availability < ApplicationRecord
  belongs_to :user

  DAY_NAMES = %w[Domingo Lunes Martes Miércoles Jueves Viernes Sábado].freeze

  validates :day_of_week, presence: true, inclusion: { in: 0..6 }
  validates :start_time, presence: true
  validates :end_time, presence: true
  validate :end_after_start

  scope :active, -> { where(active: true) }
  scope :for_day, ->(day) { where(day_of_week: day) }

  def day_name
    DAY_NAMES[day_of_week]
  end

  def formatted_range
    "#{start_time.strftime('%H:%M')} - #{end_time.strftime('%H:%M')}"
  end

  private

  def end_after_start
    return unless start_time && end_time
    if end_time <= start_time
      errors.add(:end_time, "debe ser posterior a la hora de inicio")
    end
  end
end
