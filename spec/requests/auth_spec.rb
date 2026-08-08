# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Auth' do
  describe 'POST /api/v1/auth/register' do
    it 'creates the user and returns a token' do
      post_json '/api/v1/auth/register',
                { name: 'Ana', email: 'ana@example.com', password: 'password123' }

      expect(last_response.status).to eq(201)
      expect(json_body[:token]).to be_a(String)
      expect(json_body.dig(:user, :email)).to eq('ana@example.com')
    end

    it 'rejects missing parameters' do
      post_json '/api/v1/auth/register', { email: 'ana@example.com' }

      expect(last_response.status).to eq(422)
      expect(json_body.dig(:error, :details, :missing)).to include('name', 'password')
    end

    it 'rejects a short password' do
      post_json '/api/v1/auth/register', { name: 'Ana', email: 'a@example.com', password: '123' }

      expect(last_response.status).to eq(422)
    end
  end

  describe 'POST /api/v1/auth/login' do
    before { create_user(email: 'ana@example.com', password: 'password123') }

    it 'authenticates with valid credentials' do
      post_json '/api/v1/auth/login', { email: 'ana@example.com', password: 'password123' }

      expect(last_response.status).to eq(200)
      expect(json_body[:token]).to be_a(String)
    end

    it 'refuses invalid credentials' do
      post_json '/api/v1/auth/login', { email: 'ana@example.com', password: 'wrong-one' }

      expect(last_response.status).to eq(401)
      expect(json_body.dig(:error, :code)).to eq('unauthorized')
    end
  end

  describe 'GET /api/v1/auth/me' do
    it 'returns the user behind the token' do
      user = create_user

      get '/api/v1/auth/me', {}, auth_header(user)

      expect(last_response.status).to eq(200)
      expect(json_body[:id]).to eq(user.id)
    end

    it 'requires a token' do
      get '/api/v1/auth/me'

      expect(last_response.status).to eq(401)
    end
  end
end
