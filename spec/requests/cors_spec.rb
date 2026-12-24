# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'CORS' do
  it 'lets browsers on other origins read the pagination and retry headers' do
    get '/api/v1/states', headers: { 'Origin' => 'https://example.com' }

    exposed = response.headers['Access-Control-Expose-Headers'].to_s.split(/,\s*/)

    expect(response.headers['Access-Control-Allow-Origin']).to eq('*')
    expect(exposed).to contain_exactly('Link', 'X-Total-Pages', 'X-Total-Count', 'Retry-After')
  end
end
