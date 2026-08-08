# frozen_string_literal: true

# Access log: one JSON line per request.
class RequestLogger
  def initialize(app)
    @app = app
    @logger = Logger.new($stdout)
  end

  def call(env)
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    status, headers, body = @app.call(env)
    duration = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000).round(2)

    @logger.info(Oj.dump({
                           method: env['REQUEST_METHOD'],
                           path: env['PATH_INFO'],
                           status: status,
                           duration_ms: duration,
                           request_id: env['HTTP_X_REQUEST_ID']
                         }, mode: :compat))

    [status, headers, body]
  end
end
