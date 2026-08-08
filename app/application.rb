# frozen_string_literal: true

require 'rack'

# Wires up the middleware stack and mounts the route namespaces.
Application = Rack::Builder.app do
  use Rack::Deflater
  use RequestLogger unless APP_ENV == 'test'

  map('/health') { run Routes::Health }
  map('/api/v1/auth') { run Routes::Auth }
  map('/api/v1/users') { run Routes::Users }

  run Routes::Base # JSON 404 for any unmapped route
end
