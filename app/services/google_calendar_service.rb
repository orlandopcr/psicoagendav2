class GoogleCalendarService
  CALENDAR_ID = "primary"

  def initialize(user)
    @user = user
    @service = Google::Apis::CalendarV3::CalendarService.new
    @service.authorization = authorize!
  end

  def create_event(appointment)
    event = Google::Apis::CalendarV3::Event.new(
      summary: "#{appointment.service.name} - #{other_party(appointment)}",
      description: build_description(appointment),
      start: Google::Apis::CalendarV3::EventDateTime.new(
        date_time: appointment.start_at.iso8601,
        time_zone: @user.timezone || "America/Santiago"
      ),
      end: Google::Apis::CalendarV3::EventDateTime.new(
        date_time: appointment.end_at.iso8601,
        time_zone: @user.timezone || "America/Santiago"
      ),
      reminders: Google::Apis::CalendarV3::Event::Reminders.new(
        use_default: false,
        overrides: [
          Google::Apis::CalendarV3::EventReminder.new(reminder_method: "email", minutes: 60),
          Google::Apis::CalendarV3::EventReminder.new(reminder_method: "popup", minutes: 30)
        ]
      )
    )

    if appointment.meeting_url.present?
      event.location = appointment.meeting_url
    end

    result = @service.insert_event(CALENDAR_ID, event)
    appointment.update_column(:google_event_id, result.id) if @user == appointment.professional
    result
  end

  def update_event(appointment)
    return unless appointment.google_event_id

    event = @service.get_event(CALENDAR_ID, appointment.google_event_id)
    event.start.date_time = appointment.start_at.iso8601
    event.end.date_time = appointment.end_at.iso8601
    event.summary = "#{appointment.service.name} - #{other_party(appointment)}"

    @service.update_event(CALENDAR_ID, appointment.google_event_id, event)
  end

  def delete_event(appointment)
    return unless appointment.google_event_id
    @service.delete_event(CALENDAR_ID, appointment.google_event_id)
  rescue Google::Apis::ClientError => e
    Rails.logger.warn "Could not delete Google Calendar event: #{e.message}"
  end

  private

  def authorize!
    refresh_token_if_needed!

    credentials = Google::Auth::UserRefreshCredentials.new(
      client_id: ENV["GOOGLE_CLIENT_ID"],
      client_secret: ENV["GOOGLE_CLIENT_SECRET"],
      scope: ["https://www.googleapis.com/auth/calendar"],
      access_token: @user.google_access_token,
      refresh_token: @user.google_refresh_token,
      expires_at: @user.google_token_expires_at
    )
    credentials
  end

  def refresh_token_if_needed!
    return unless @user.google_token_expires_at && @user.google_token_expires_at < Time.current

    client = OAuth2::Client.new(
      ENV["GOOGLE_CLIENT_ID"],
      ENV["GOOGLE_CLIENT_SECRET"],
      site: "https://oauth2.googleapis.com",
      token_url: "/token"
    )

    token = OAuth2::AccessToken.from_hash(client, refresh_token: @user.google_refresh_token)
    new_token = token.refresh!

    @user.update!(
      google_access_token: new_token.token,
      google_token_expires_at: Time.at(new_token.expires_at)
    )
  end

  def other_party(appointment)
    if @user == appointment.professional
      appointment.patient.full_name
    else
      appointment.professional.full_name
    end
  end

  def build_description(appointment)
    lines = []
    lines << "Servicio: #{appointment.service.name}"
    lines << "Duración: #{appointment.service.formatted_duration}"
    lines << "Profesional: #{appointment.professional.full_name}"
    lines << "Paciente: #{appointment.patient.full_name}"
    lines << ""
    lines << "Notas: #{appointment.patient_notes}" if appointment.patient_notes.present?
    lines << ""
    lines << "Enlace: #{appointment.meeting_url}" if appointment.meeting_url.present?
    lines.join("\n")
  end
end
