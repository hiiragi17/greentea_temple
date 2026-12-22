require 'rails_helper'

RSpec.describe 'Api::V1 locale', type: :request do
  def spot_columns(label)
    {
      name: "#{label}の名前", description: "#{label}の説明", address: "#{label}の住所",
      access: "#{label}のアクセス", business_hours: "#{label}の営業時間", holiday: "#{label}の定休日"
    }
  end

  def english_columns(label)
    {
      name_en: "#{label} name", description_en: "#{label} description", address_en: "#{label} address",
      access_en: "#{label} access", business_hours_en: "#{label} hours", holiday_en: "#{label} holiday"
    }
  end

  def japanese(label)
    spot_columns(label).stringify_keys
  end

  def english(label)
    english_columns(label).transform_keys { |key| key.to_s.delete_suffix('_en') }
  end

  let(:coordinates) { { latitude: 34.9676, longitude: 135.7741 } }
  let!(:greentea) do
    create(:greentea, **spot_columns('抹茶店'), **english_columns('Tea'), **coordinates)
  end
  let!(:temple) do
    create(:temple, **spot_columns('神社'), **english_columns('Shrine'), **coordinates)
  end
  let(:genre) { create(:genre, name: 'パフェ', name_en: 'Parfait') }
  let(:area) { create(:area, name: '伏見区', name_en: 'Fushimi') }

  before do
    create(:greentea_genre, greentea: greentea, genre: genre)
    create(:temple_area, temple: temple, area: area)
  end

  def get_json(path, params = {}, headers = {})
    get path, params: params, headers: headers
    expect(response).to have_http_status(:ok)
    response.parsed_body
  end

  describe 'spot list and detail' do
    it 'returns English values for greenteas with locale=en' do
      list = get_json('/api/v1/greenteas', { locale: 'en' })['greenteas'].first
      detail = get_json("/api/v1/greenteas/#{greentea.id}", { locale: 'en' })['greentea']

      [list, detail].each do |json|
        expect(json).to include(english('Tea'))
        expect(json['genres']).to eq([{ 'id' => genre.id, 'name' => 'Parfait' }])
      end
      expect(detail['nearby_temples'].first['name']).to eq('Shrine name')
    end

    it 'returns English values for temples with locale=en' do
      list = get_json('/api/v1/temples', { locale: 'en' })['temples'].first
      detail = get_json("/api/v1/temples/#{temple.id}", { locale: 'en' })['temple']

      [list, detail].each do |json|
        expect(json).to include(english('Shrine'))
        expect(json['areas']).to eq([{ 'id' => area.id, 'name' => 'Fushimi' }])
      end
      expect(detail['nearby_greenteas'].first['name']).to eq('Tea name')
    end

    it 'returns Japanese values without locale, with locale=ja or with an unsupported locale' do
      [{}, { locale: 'ja' }, { locale: 'fr' }].each do |params|
        json = get_json("/api/v1/greenteas/#{greentea.id}", params)['greentea']

        expect(json).to include(japanese('抹茶店'))
        expect(json['genres'].first['name']).to eq('パフェ')
        expect(json['nearby_temples'].first['name']).to eq('神社の名前')
      end
    end

    it 'falls back to Japanese for blank or missing *_en values' do
      greentea.update!(name_en: '', address_en: nil)
      genre.update!(name_en: nil)

      json = get_json("/api/v1/greenteas/#{greentea.id}", { locale: 'en' })['greentea']

      expect(json).to include('name' => '抹茶店の名前', 'address' => '抹茶店の住所', 'access' => 'Tea access')
      expect(json['genres'].first['name']).to eq('パフェ')
    end
  end

  it 'returns English genre and area names with locale=en' do
    expect(get_json('/api/v1/genres', { locale: 'en' })['genres'].pluck('name')).to eq(['Parfait'])
    expect(get_json('/api/v1/areas', { locale: 'en' })['areas'].pluck('name')).to eq(['Fushimi'])
  end

  it 'returns English names from nearby search with locale=en' do
    json = get_json('/api/v1/nearby', { lat: coordinates[:latitude], lng: coordinates[:longitude], locale: 'en' })

    expect(json['greenteas'].pluck('name')).to eq(['Tea name'])
    expect(json['temples'].pluck('name')).to eq(['Shrine name'])
  end

  describe 'authenticated endpoints' do
    let(:user) { User.create!(name: '抹茶ファン') }
    let(:headers) { { 'Authorization' => "Bearer #{JwtService.encode({ user_id: user.id })}" } }

    it 'returns English spot values in likes with locale=en' do
      create(:greentea_like, user: user, greentea: greentea)
      create(:temple_like, user: user, temple: temple)

      greentea_like = get_json('/api/v1/greentea_likes', { locale: 'en' }, headers)['greentea_likes'].first
      temple_like = get_json('/api/v1/temple_likes', { locale: 'en' }, headers)['temple_likes'].first

      expect(greentea_like['greentea']).to include(english('Tea'))
      expect(temple_like['temple']).to include(english('Shrine'))
    end

    it 'translates route spots but not the route name and description' do
      route = user.routes.new(name: '伏見さんぽ', description: 'メモ')
      route.route_spots.build(spottable: greentea, position: 1)
      route.save!

      json = get_json("/api/v1/routes/#{route.id}", { locale: 'en' }, headers)['data']

      expect(json).to include('name' => '伏見さんぽ', 'description' => 'メモ')
      expect(json['spots'].first).to include(english('Tea').slice('name', 'address', 'access'))
    end
  end

  it 'keeps admin responses in raw values even with locale=en' do
    admin = User.create!(name: '管理者', role: :admin)
    headers = { 'Authorization' => "Bearer #{JwtService.encode({ user_id: admin.id })}" }

    patch "/api/v1/admin/greenteas/#{greentea.id}?locale=en",
          params: { greentea: { phone_number: '075-000-0000' } }, headers: headers, as: :json

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body['greentea']).to include(japanese('抹茶店'))
    expect(response.parsed_body['greentea']['genres'].first['name']).to eq('パフェ')
  end
end
