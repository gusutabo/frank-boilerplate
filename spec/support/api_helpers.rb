# frozen_string_literal: true

module ApiHelpers
  def app
    Application
  end

  def json_body
    Oj.load(last_response.body, mode: :strict, symbol_keys: true)
  end

  %i[post patch put].each do |verb|
    define_method(:"#{verb}_json") do |path, data, headers = {}|
      public_send(verb, path, Oj.dump(data, mode: :compat),
                  { 'CONTENT_TYPE' => 'application/json' }.merge(headers))
    end
  end

  def create_user(email: 'user@example.com', name: 'User', password: 'password123')
    user = User.new(name: name, email: email)
    user.password = password
    user.save
  end

  def auth_header(user)
    { 'HTTP_AUTHORIZATION' => "Bearer #{JsonToken.encode(sub: user.id, email: user.email)}" }
  end
end
