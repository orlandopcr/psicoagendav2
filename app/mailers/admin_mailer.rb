class AdminMailer < ApplicationMailer
  def test_email(to)
    mail(to: to, subject: "Test desde Citeo - #{Time.current}")
  end

  def professional_approved(user)
    @user = user
    mail(to: user.email, subject: "✅ Tu cuenta profesional en Citeo ha sido aprobada")
  end

  def professional_rejected(user)
    @user = user
    mail(to: user.email, subject: "Tu solicitud de cuenta profesional en Citeo")
  end

  def new_professional_signup(user)
    @user = user
    admin_email = ENV.fetch("ADMIN_TEST_EMAIL", "admin@citeo.cl")
    mail(to: admin_email, subject: "🔔 Nuevo profesional pendiente de aprobación: #{user.full_name}")
  end
end