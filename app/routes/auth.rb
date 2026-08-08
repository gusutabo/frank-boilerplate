# frozen_string_literal: true

module Routes
  class Auth < Base
    post '/login' do
      params_require(:email, :password)
      user = User.first(email: payload[:email].to_s.downcase.strip)
      raise Errors::Unauthorized, 'Invalid credentials' unless user&.password_matches?(payload[:password])

      json token: token_for(user), user: user.to_api_h
    end

    post '/register' do
      params_require(:name, :email, :password)
      user = User.new(name: payload[:name], email: payload[:email])
      user.password = payload[:password]
      user.save

      json({ token: token_for(user), user: user.to_api_h }, 201)
    end

    get '/me' do
      json current_user.to_api_h
    end

    helpers do
      def token_for(user)
        JsonToken.encode(sub: user.id, email: user.email)
      end
    end
  end
end
