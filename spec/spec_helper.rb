# frozen_string_literal: true

ENV['RACK_ENV'] = 'test'
ENV['JWT_SECRET'] ||= 'test-secret'

require_relative '../config/env'
require 'sequel'

# Migrate before loading models: Sequel::Model reads the schema at class-definition time.
Sequel.extension :migration
Sequel.connect(Settings.database_url) { |db| Sequel::Migrator.run(db, Settings.migrations_dir) }

require_relative '../config/environment'
require 'rack/test'

Dir[File.join(APP_ROOT, 'spec', 'support', '**', '*.rb')].sort.each { |f| require f }

RSpec.configure do |config|
  config.include Rack::Test::Methods
  config.include ApiHelpers

  config.expect_with(:rspec) { |c| c.syntax = :expect }
  config.disable_monkey_patching!
  config.order = :random

  config.around do |example|
    DB.transaction(rollback: :always, auto_savepoint: true) { example.run }
  end
end
