# frozen_string_literal: true

require 'sinatra/base'
require 'oj'

module Routes
  # Base class for every route file: JSON in/out, reusable helpers and error handling.
  class Base < Sinatra::Base
    MAX_PER_PAGE = 100

    configure do
      set :show_exceptions, false
      set :raise_errors, false
      set :dump_errors, APP_ENV == 'development'
    end

    before { content_type 'application/json' }

    helpers do
      def json(object, status_code = 200)
        status status_code
        Oj.dump(object, mode: :compat)
      end

      # Parsed JSON request body, with symbol keys.
      def payload
        @payload ||= begin
          body = request.body.read
          body.empty? ? {} : Oj.load(body, mode: :strict, symbol_keys: true)
        rescue Oj::ParseError
          raise Errors::BadRequest, 'Malformed JSON'
        end
      end

      def params_require(*keys)
        missing = keys.reject { |k| payload[k] && payload[k] != '' }
        return if missing.empty?

        raise Errors::UnprocessableEntity.new('Missing required parameters',
                                              details: { missing: missing })
      end

      def int_param(name, default:)
        Integer(params.fetch(name.to_s, default))
      rescue ArgumentError, TypeError
        raise Errors::BadRequest, "#{name} must be an integer"
      end

      # Record by id, or 404. Works for any model: find!(Post, params['id'])
      def find!(model, id)
        record = begin
          model[Integer(id)]
        rescue ArgumentError, TypeError
          nil
        end
        record || raise(Errors::NotFound, "#{model.name} not found")
      end

      # Standard paginated envelope: { data: [...], meta: {...} }
      def paginate(dataset, serialize: :to_api_h)
        page = [int_param(:page, default: 1), 1].max
        per_page = int_param(:per_page, default: 20).clamp(1, MAX_PER_PAGE)
        records = dataset.limit(per_page, (page - 1) * per_page).all

        { data: records.map(&serialize),
          meta: { page: page, per_page: per_page, total: dataset.count } }
      end

      # Validates the token without hitting the database; current_user loads the row.
      def token_claims
        @token_claims ||= begin
          header = request.env['HTTP_AUTHORIZATION'].to_s
          raise Errors::Unauthorized, 'Missing Authorization header' unless header.start_with?('Bearer ')

          JsonToken.decode(header.split(' ', 2).last)
        end
      end
      alias_method :authenticate!, :token_claims

      def current_user
        @current_user ||= User[token_claims['sub']] ||
                          raise(Errors::Unauthorized, 'Token subject no longer exists')
      end
    end

    error Errors::ApiError do
      err = env['sinatra.error']
      json err.to_h, err.status
    end

    error Sequel::ValidationFailed do
      err = env['sinatra.error']
      json Errors::UnprocessableEntity.new(err.message, details: err.model.errors.to_h).to_h, 422
    end

    error Sequel::UniqueConstraintViolation do
      json Errors::Conflict.new('Record already exists').to_h, 409
    end

    not_found do
      json Errors::NotFound.new('Route not found').to_h, 404
    end

    error StandardError do
      err = env['sinatra.error']
      warn "[error] #{err.class}: #{err.message}\n#{err.backtrace&.first(10)&.join("\n")}"
      json({ error: { code: 'internal_error', message: 'Internal error' } }, 500)
    end
  end
end
