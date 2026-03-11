source "https://rubygems.org"

ruby "3.3.9"

gem "rails", "~> 7.1"
gem "sprockets-rails"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "tailwindcss-rails"
gem "jbuilder"
gem "bootsnap", require: false

# Auth
gem "devise", "~> 4.9"
gem "omniauth-google-oauth2", "~> 1.1"
gem "omniauth-rails_csrf_protection"

# Google Calendar
gem "google-apis-calendar_v3"
gem "googleauth"
gem "oauth2"

# Pagination
gem "pagy", "~> 6.0"

# Slugs
gem "friendly_id", "~> 5.5"

# Background jobs
gem "sidekiq", "~> 7.3"
gem "connection_pool", "~> 2.4"
gem "resend", "~> 0.17"

group :development, :test do
  gem "debug", platforms: %i[mri windows]
  gem "dotenv-rails"
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
end

group :development do
  gem "web-console"
  gem "letter_opener"
  gem "letter_opener_web"
end

group :test do
  gem "capybara"
  gem "selenium-webdriver"
end

