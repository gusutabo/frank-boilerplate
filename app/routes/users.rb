# frozen_string_literal: true

module Routes
  # Example CRUD — copy this file as the starting point for new resources.
  class Users < Base
    before { authenticate! }

    get '/' do
      json paginate(User.order(:id))
    end

    get '/:id' do
      json find!(User, params['id']).to_api_h
    end

    patch '/:id' do
      user = find!(User, params['id'])
      user.set(payload.slice(:name, :email))
      user.password = payload[:password] if payload.key?(:password)
      user.save

      json user.to_api_h
    end

    delete '/:id' do
      find!(User, params['id']).destroy
      status 204
      ''
    end
  end
end
