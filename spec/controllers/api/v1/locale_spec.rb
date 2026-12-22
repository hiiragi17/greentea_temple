require 'rails_helper'

RSpec.describe Api::V1::BaseController, type: :controller do
  controller do
    def index
      render json: { locale: I18n.locale }
    end
  end

  def requested_locale(params = {})
    get :index, params: params
    response.parsed_body['locale']
  end

  it 'defaults to ja when locale is not given' do
    expect(requested_locale).to eq('ja')
  end

  it 'uses en when locale=en' do
    expect(requested_locale(locale: 'en')).to eq('en')
  end

  it 'falls back to ja for an unsupported locale' do
    expect(requested_locale(locale: 'fr')).to eq('ja')
  end

  it 'falls back to ja for a malformed locale value' do
    expect(requested_locale(locale: { 'a' => 'en' })).to eq('ja')
  end

  it 'restores the previous locale after the request' do
    requested_locale(locale: 'en')

    expect(I18n.locale).to eq(I18n.default_locale)
  end
end
