# frozen_string_literal: true

threads_count = Integer(ENV.fetch('MAX_THREADS', 5))
threads threads_count, threads_count

port Integer(ENV.fetch('PORT', 9292))
environment ENV.fetch('RACK_ENV', 'development')

workers Integer(ENV.fetch('WEB_CONCURRENCY', 0))
preload_app! if Integer(ENV.fetch('WEB_CONCURRENCY', 0)).positive?

before_fork { DB.disconnect if defined?(DB) }
on_worker_boot { DB.disconnect if defined?(DB) }
