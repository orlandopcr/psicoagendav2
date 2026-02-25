class SlotGeneratorService
  SLOT_INTERVAL = 30 # minutes between slot starts

  def initialize(professional:, date:, service:)
    @professional = professional
    @date = date.is_a?(String) ? Date.parse(date) : date
    @service = service
    @duration = service.duration_minutes
  end

  def call
    return [] if @date < Date.current

    availabilities = @professional.availabilities
                                   .active
                                   .for_day(@date.wday)
                                   .order(:start_time)

    return [] if availabilities.empty?

    existing_appointments = @professional.professional_appointments
                                         .where(status: [:pending, :confirmed])
                                         .where(start_at: @date.beginning_of_day..@date.end_of_day)
                                         .pluck(:start_at, :end_at)

    blocked = @professional.blocked_slots
                           .active_on(@date)
                           .pluck(:start_at, :end_at)

    slots = []

    availabilities.each do |availability|
      current_time = @date.in_time_zone(@professional.timezone || "America/Santiago")
                          .change(hour: availability.start_time.hour, min: availability.start_time.min)
      end_time = @date.in_time_zone(@professional.timezone || "America/Santiago")
                      .change(hour: availability.end_time.hour, min: availability.end_time.min)

      while current_time + @duration.minutes <= end_time
        slot_end = current_time + @duration.minutes

        # Skip past slots
        if @date == Date.current && current_time <= Time.current + 30.minutes
          current_time += SLOT_INTERVAL.minutes
          next
        end

        # Check for overlapping appointments
        overlapping = existing_appointments.any? { |apt_start, apt_end|
          current_time < apt_end && slot_end > apt_start
        }

        # Check for blocked slots
        blocked_overlap = blocked.any? { |block_start, block_end|
          current_time < block_end && slot_end > block_start
        }

        unless overlapping || blocked_overlap
          slots << {
            start_at: current_time.iso8601,
            end_at: slot_end.iso8601,
            formatted: current_time.strftime("%H:%M")
          }
        end

        current_time += SLOT_INTERVAL.minutes
      end
    end

    slots
  end
end
