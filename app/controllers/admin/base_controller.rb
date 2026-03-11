class Admin::BaseController < ApplicationController
  layout "admin"
  before_action :require_admin!

  def test_email
    recipient = ENV.fetch("ADMIN_TEST_EMAIL", current_user.email)
    AdminMailer.test_email(recipient).deliver_now
    redirect_back fallback_location: admin_dashboard_path, notice: "Email de prueba enviado a #{recipient}"
  rescue => e
    Rails.logger.error "Test email failed: #{e.class} - #{e.message}"
    redirect_back fallback_location: admin_dashboard_path, alert: "Error enviando email: #{e.message}"
  end
end
