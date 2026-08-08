# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Users' do
  let(:user) { create_user }
  let(:headers) { auth_header(user) }

  it 'requires authentication' do
    get '/api/v1/users'

    expect(last_response.status).to eq(401)
  end

  it 'lists users with pagination' do
    user
    create_user(email: 'other@example.com')

    get '/api/v1/users', { per_page: 1 }, headers

    expect(last_response.status).to eq(200)
    expect(json_body[:data].size).to eq(1)
    expect(json_body.dig(:meta, :total)).to eq(2)
  end

  it 'shows a single user' do
    get "/api/v1/users/#{user.id}", {}, headers

    expect(json_body[:email]).to eq(user.email)
  end

  it 'returns 404 for an unknown id' do
    get '/api/v1/users/999999', {}, headers

    expect(last_response.status).to eq(404)
  end

  it 'updates the name' do
    patch_json "/api/v1/users/#{user.id}", { name: 'New Name' }, headers

    expect(last_response.status).to eq(200)
    expect(json_body[:name]).to eq('New Name')
  end

  it 'deletes the user' do
    target = create_user(email: 'del@example.com')

    delete "/api/v1/users/#{target.id}", {}, headers

    expect(last_response.status).to eq(204)
    expect(User[target.id]).to be_nil
  end
end
