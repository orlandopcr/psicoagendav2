class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAILER_FROM", "notificaciones@psicoagenda.cl")
  layout "mailer"
end
