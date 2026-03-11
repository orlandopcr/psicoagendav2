class Admin::BaseController < ApplicationController
  layout "admin"
  before_action :require_admin!

  def test_email
    AdminMailer.test_email(current_user.email).deliver_now
    redirect_back fallback_location: admin_dashboard_path, notice: "Email de prueba enviado a #{current_user.email}"
  rescue => e
    Rails.logger.error "Test email failed: #{e.class} - #{e.message}"
    redirect_back fallback_location: admin_dashboard_path, alert: "Error enviando email: #{e.message}"
  end
end
