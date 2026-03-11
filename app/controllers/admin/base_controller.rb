class Admin::BaseController < ApplicationController
  layout "admin"
  before_action :require_admin!

  def test_email
    begin
      AdminMailer.test_email(current_user.email).deliver_now
      redirect_back fallback_location: admin_dashboard_path, notice: "Email de prueba enviado a #{current_user.email}"
    rescue => e
      redirect_back fallback_location: admin_dashboard_path, alert: "Error enviando email: #{e.message}"
    end
  end
end
