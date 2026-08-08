# frozen_string_literal: true

require 'jwt'

# Encodes/decodes the API access JWTs.
module JsonToken
  ALGORITHM = 'HS256'

  module_function

  def encode(payload)
    now = Time.now.to_i
    JWT.encode(payload.merge(iat: now, exp: now + Settings.jwt_ttl), Settings.jwt_secret, ALGORITHM)
  end

  def decode(token)
    JWT.decode(token, Settings.jwt_secret, true, algorithm: ALGORITHM).first
  rescue JWT::DecodeError => e
    raise Errors::Unauthorized, "Invalid token: #{e.message}"
  end
end
