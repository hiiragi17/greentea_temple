require 'rails_helper'

RSpec.describe 'Api::V1::Admin English columns', type: :request do
  let(:admin) { User.create!(name: '管理者', role: :admin) }
  let(:headers) { { 'Authorization' => "Bearer #{JwtService.encode({ user_id: admin.id })}" } }
  let(:english) do
    {
      name_en: 'Name', description_en: 'Description', address_en: 'Address',
      access_en: 'Access', business_hours_en: '10:00-18:00', holiday_en: 'Mondays'
    }
  end

  { greentea: Greentea, temple: Temple }.each do |spot, model|
    describe "#{spot} の *_en 列" do
      let(:attributes) { attributes_for(spot, name: '日本語の名前').merge(english) }

      it 'saves them on create and returns raw values' do
        post "/api/v1/admin/#{spot}s?locale=en", params: { spot => attributes }, headers: headers, as: :json

        expect(response).to have_http_status(:created)
        expect(response.parsed_body[spot.to_s]).to include(english.stringify_keys.merge('name' => '日本語の名前'))
        expect(model.last).to have_attributes(english)
      end

      it 'updates them and keeps the omitted ones' do
        record = create(spot, **english)

        patch "/api/v1/admin/#{spot}s/#{record.id}",
              params: { spot => { name_en: 'Renamed' } }, headers: headers, as: :json

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body[spot.to_s]).to include('name_en' => 'Renamed', 'holiday_en' => 'Mondays')
        expect(record.reload).to have_attributes(name_en: 'Renamed', holiday_en: 'Mondays')
      end

      it 'returns both languages unchanged from the admin detail, whatever the locale' do
        record = create(spot, name: '日本語の名前', **english)

        get "/api/v1/admin/#{spot}s/#{record.id}?locale=en", headers: headers

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body[spot.to_s]).to include(english.stringify_keys.merge('name' => '日本語の名前'))
      end

      it 'rejects the admin detail without an admin token' do
        record = create(spot)
        general = User.create!(name: '一般', role: :general)

        get "/api/v1/admin/#{spot}s/#{record.id}"
        expect(response).to have_http_status(:unauthorized)

        get "/api/v1/admin/#{spot}s/#{record.id}",
            headers: { 'Authorization' => "Bearer #{JwtService.encode({ user_id: general.id })}" }
        expect(response).to have_http_status(:forbidden)
      end

      it 'returns 404 for a missing record' do
        get "/api/v1/admin/#{spot}s/0", headers: headers

        expect(response).to have_http_status(:not_found)
      end

      it 'does not expose them on the public detail API' do
        record = create(spot, **english)

        get "/api/v1/#{spot}s/#{record.id}"

        expect(response.parsed_body[spot.to_s].keys).not_to include(*english.keys.map(&:to_s))
      end
    end
  end
end
