class GoogleCalendarController < ApplicationController
  def connect
    redirect_to user_google_oauth2_omniauth_authorize_path, allow_other_host: true
  end

  def disconnect
    current_user.update!(
      google_access_token: nil,
      google_refresh_token: nil,
      google_uid: nil,
      google_token_expires_at: nil,
      google_calendar_sync: false
    )
    redirect_to profile_path, notice: "Google Calendar desconectado"
  end
end
