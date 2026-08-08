# frozen_string_literal: true

require 'sequel'
require 'logger'

DB = Sequel.connect(
  Settings.database_url,
  max_connections: Settings.db_pool,
  logger: (APP_ENV == 'development' ? Logger.new($stdout) : nil)
)

Sequel.extension :migration
DB.extension :pg_json
Sequel::Model.plugin :timestamps, update_on_create: true
Sequel::Model.plugin :validation_helpers
