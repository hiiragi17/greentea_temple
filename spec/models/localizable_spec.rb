require 'rails_helper'

RSpec.describe Localizable do
  let(:greentea) { create(:greentea, name: '祇園辻利', name_en: 'Gion Tsujiri', address_en: '') }

  def localized(record, attribute, locale)
    I18n.with_locale(locale) { record.localized(attribute) }
  end

  it 'returns the Japanese value when locale is ja' do
    expect(localized(greentea, :name, :ja)).to eq('祇園辻利')
  end

  it 'returns the English value when locale is en and the column is set' do
    expect(localized(greentea, :name, :en)).to eq('Gion Tsujiri')
  end

  it 'falls back to Japanese when the English column is nil' do
    expect(localized(greentea, :description, :en)).to eq(greentea.description)
  end

  it 'falls back to Japanese when the English column is blank' do
    expect(localized(greentea, :address, :en)).to eq(greentea.address)
  end

  it 'falls back to Japanese when no column exists for the locale' do
    expect(localized(greentea, :name, :fr)).to eq('祇園辻利')
  end

  it 'works for genres, areas and temples' do
    genre = create(:genre, name: 'パフェ', name_en: 'Parfait')
    area = create(:area, name: '東山')
    temple = create(:temple, name_en: 'Temple EN')

    expect(localized(genre, :name, :en)).to eq('Parfait')
    expect(localized(area, :name, :en)).to eq('東山')
    expect(localized(temple, :name, :en)).to eq('Temple EN')
  end
end
