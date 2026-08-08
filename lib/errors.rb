# frozen_string_literal: true

module Errors
  class ApiError < StandardError
    attr_reader :status, :code, :details

    def initialize(message = nil, status: 500, code: 'internal_error', details: nil)
      super(message || code)
      @status = status
      @code = code
      @details = details
    end

    def to_h
      body = { error: { code: code, message: message } }
      body[:error][:details] = details if details
      body
    end
  end

  class BadRequest < ApiError
    def initialize(message = 'Bad request', details: nil)
      super(message, status: 400, code: 'bad_request', details: details)
    end
  end

  class Unauthorized < ApiError
    def initialize(message = 'Not authenticated')
      super(message, status: 401, code: 'unauthorized')
    end
  end

  class Forbidden < ApiError
    def initialize(message = 'Access denied')
      super(message, status: 403, code: 'forbidden')
    end
  end

  class NotFound < ApiError
    def initialize(message = 'Resource not found')
      super(message, status: 404, code: 'not_found')
    end
  end

  class Conflict < ApiError
    def initialize(message = 'State conflict')
      super(message, status: 409, code: 'conflict')
    end
  end

  class UnprocessableEntity < ApiError
    def initialize(message = 'Unprocessable entity', details: nil)
      super(message, status: 422, code: 'unprocessable_entity', details: details)
    end
  end
end
