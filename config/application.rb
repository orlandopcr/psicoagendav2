require_relative "boot"
require "rails/all"

Bundler.require(*Rails.groups)

module PsicoagendaV2
  class Application < Rails::Application
    config.load_defaults 7.1
    config.autoload_lib(ignore: %w[assets tasks])
    config.time_zone = "America/Santiago"
    config.i18n.default_locale = :es
    config.i18n.available_locales = [:es, :en]
    config.active_job.queue_adapter = :sidekiq
  end
end
