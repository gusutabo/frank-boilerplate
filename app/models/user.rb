# frozen_string_literal: true

require 'bcrypt'

class User < Sequel::Model
  MIN_PASSWORD_LENGTH = 8

  def email=(value)
    super(value.to_s.downcase.strip)
  end

  def password=(plain)
    # The `::` prefix is required: Sequel::Model already defines an Errors constant.
    if plain.to_s.length < MIN_PASSWORD_LENGTH
      raise ::Errors::UnprocessableEntity,
            "password must be at least #{MIN_PASSWORD_LENGTH} characters long"
    end

    self.password_digest = BCrypt::Password.create(plain)
  end

  def password_matches?(plain)
    return false if password_digest.to_s.empty?

    BCrypt::Password.new(password_digest) == plain
  end

  # Public shape of the record — what the API returns.
  def to_api_h
    { id: id, name: name, email: email,
      created_at: created_at&.iso8601, updated_at: updated_at&.iso8601 }
  end

  def validate
    super
    validates_presence %i[name email password_digest]
    validates_format(/\A[^@\s]+@[^@\s]+\z/, :email, message: 'is not a valid email')
    validates_unique :email
  end
end
