# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Health' do
  it 'reports ok' do
    get '/health'

    expect(last_response.status).to eq(200)
    expect(json_body[:status]).to eq('ok')
  end

  it 'reports database status' do
    get '/health/ready'

    expect(last_response.status).to eq(200)
    expect(json_body[:database]).to eq('up')
  end

  it 'returns a JSON 404 for unknown routes' do
    get '/does-not-exist'

    expect(last_response.status).to eq(404)
    expect(json_body.dig(:error, :code)).to eq('not_found')
  end
end
