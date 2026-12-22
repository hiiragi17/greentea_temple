require 'rails_helper'

RSpec.describe Api::V1::BaseController, type: :controller do
  controller do
    # with_request_locale の内外で I18n.locale がどうなるかを観測する。
    def index
      inside = with_request_locale { I18n.locale }
      render json: { inside: inside, outside: I18n.locale }
    end

    def show
      with_request_locale { raise 'boom' }
    end
  end

  def locales(params = {})
    get :index, params: params
    response.parsed_body.symbolize_keys.transform_values(&:to_sym)
  end

  it 'uses ja inside the scope when locale is not given' do
    expect(locales).to include(inside: :ja)
  end

  it 'uses en inside the scope when locale=en' do
    expect(locales(locale: 'en')).to include(inside: :en)
  end

  it 'falls back to ja for an unsupported locale' do
    expect(locales(locale: 'fr')).to include(inside: :ja)
  end

  it 'falls back to ja for a malformed locale value' do
    expect(locales(locale: { 'a' => 'en' })).to include(inside: :ja)
  end

  it 'does not switch the locale outside the scope (e.g. validation messages)' do
    expect(locales(locale: 'en')).to include(outside: :ja)
  end

  it 'restores a non-default previous locale after the scope' do
    I18n.with_locale(:en) do
      get :index, params: { locale: 'ja' }

      expect(response.parsed_body).to include('inside' => 'ja', 'outside' => 'en')
      expect(I18n.locale).to eq(:en)
    end
  end

  it 'restores the previous locale even when the block raises' do
    routes.draw { get 'show' => 'api/v1/base#show' }

    expect { get :show, params: { locale: 'en' } }.to raise_error('boom')
    expect(I18n.locale).to eq(I18n.default_locale)
  end
end

RSpec.describe Api::V1::Admin::BaseController, type: :controller do
  controller do
    skip_before_action :require_admin!

    def index
      render json: { inside: with_request_locale { I18n.locale } }
    end
  end

  it 'ignores ?locale so admin APIs always see the raw (default locale) values' do
    get :index, params: { locale: 'en' }

    expect(response.parsed_body).to eq('inside' => 'ja')
  end
end
