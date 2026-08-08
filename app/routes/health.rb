# frozen_string_literal: true

module Routes
  # Mounted at /health (see app/application.rb).
  class Health < Base
    get '/' do
      json(status: 'ok', env: APP_ENV, time: Time.now.utc.iso8601)
    end

    get '/ready' do
      DB.test_connection
      json(status: 'ready', database: 'up')
    rescue Sequel::DatabaseError => e
      json({ status: 'degraded', database: 'down', message: e.message }, 503)
    end
  end
end
