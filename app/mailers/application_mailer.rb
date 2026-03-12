class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAILER_FROM", "Citeo <noreply@citeo.cl>")
  layout "mailer"
end
