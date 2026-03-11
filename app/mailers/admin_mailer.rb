class AdminMailer < ApplicationMailer
  def test_email(to)
    mail(to: to, subject: "Test desde Citeo - #{Time.current}")
  end
end