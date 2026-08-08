# frozen_string_literal: true

require_relative 'env'

Bundler.require(:default, APP_ENV.to_sym)

require_relative 'database'

# Order matters: models read the schema at class-definition time, and routes inherit from Routes::Base.
Dir[File.join(APP_ROOT, 'lib', '**', '*.rb')].sort.each { |f| require f }
Dir[File.join(APP_ROOT, 'app', 'models', '**', '*.rb')].sort.each { |f| require f }
Dir[File.join(APP_ROOT, 'app', 'middleware', '**', '*.rb')].sort.each { |f| require f }

require_relative '../app/routes/base'
Dir[File.join(APP_ROOT, 'app', 'routes', '**', '*.rb')].sort.each { |f| require f }

require_relative '../app/application'
