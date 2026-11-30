source "https://rubygems.org"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.1.4", ">= 8.1.4.1"
# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"
# Use postgresql as the database for Active Record
gem "pg", "~> 1.1"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 5.0"
# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Use Tailwind CSS [https://github.com/rails/tailwindcss-rails]
gem "tailwindcss-rails"
# Organiza el código en packs por dominio (packs/*) [https://github.com/rubyatscale/packs-rails]
gem "packs-rails"
# Traducciones de Rails al español (fechas, validaciones) [https://github.com/svenfuchs/rails-i18n]
gem "rails-i18n"
# Lectura de CSV (seed e importación). Desde Ruby 3.4 ya no viene incluida.
gem "csv"
# Algoritmo de repetición espaciada FSRS-6 [https://github.com/ondrejrohon/fsrs_ruby]
# Versión exacta a propósito: gema poco usada, auditada en esta versión (sin dependencias,
# sin acceso a red/archivos). Solo se usa a través de Srs::Scheduler. Ver docs/decisions/0004.
gem "fsrs_ruby", "1.0.0"
# Componentes de UI reutilizables y testeables (app/components) [https://viewcomponent.org]
gem "view_component"
# Firmas de tipos de Sorbet en tiempo de ejecución (sig { ... }) [https://sorbet.org]
gem "sorbet-runtime"
# Use Redis adapter to run Action Cable in production
# gem "redis", ">= 4.0.1"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem "thruster", require: false

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Audits gems for known security defects (use config/bundler-audit.yml to ignore issues)
  gem "bundler-audit", require: false

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false

  # Chequeo de tipos estático (bin/srb tc) y RBI de gemas y DSL de Rails [https://sorbet.org]
  gem "sorbet", require: false
  gem "tapioca", ">= 0.17", require: false
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"
end

group :test do
  # Use system testing [https://guides.rubyonrails.org/testing.html#system-testing]
  gem "capybara"
  gem "selenium-webdriver"
end
