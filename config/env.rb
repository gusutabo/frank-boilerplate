# frozen_string_literal: true

# Single source of truth for environment and configuration.
# Loaded by the app, the Rakefile and the specs — none of them duplicates defaults.
require 'bundler/setup'
require 'dotenv'

APP_ENV = ENV.fetch('RACK_ENV', 'development')
APP_ROOT = File.expand_path('..', __dir__)

Dotenv.load(File.join(APP_ROOT, ".env.#{APP_ENV}"), File.join(APP_ROOT, '.env'))

module Settings
  module_function

  def database_url
    return ENV.fetch('TEST_DATABASE_URL', default_database_url) if APP_ENV == 'test'

    ENV.fetch('DATABASE_URL', default_database_url)
  end

  def default_database_url
    "postgres://postgres:postgres@localhost:5432/sinatra_boilerplate_#{APP_ENV}"
  end

  def db_pool
    Integer(ENV.fetch('DB_POOL', ENV.fetch('MAX_THREADS', 5)))
  end

  def jwt_secret
    ENV.fetch('JWT_SECRET') { raise 'JWT_SECRET is not set' }
  end

  def jwt_ttl
    Integer(ENV.fetch('JWT_TTL', 3600))
  end

  def migrations_dir
    File.join(APP_ROOT, 'db', 'migrate')
  end
end
