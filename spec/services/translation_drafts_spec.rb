require 'rails_helper'

RSpec.describe TranslationDrafts do
  let!(:genre) { Genre.create!(name: 'パフェ') }

  def entry(draft: 'Parfait', source: 'パフェ', type: 'genres', id: genre.id)
    { 'type' => type, 'id' => id, 'source' => { 'name' => source }, 'en' => { 'name' => draft } }
  end

  describe '.export' do
    it 'lists only the blank English fields that have Japanese text' do
      temple = create(:temple, name: '清水寺', name_en: 'Kiyomizu-dera Temple', holiday: nil)

      entries = described_class.export
      temple_entry = entries.find { |e| e['type'] == 'temples' && e['id'] == temple.id }

      expect(temple_entry['source'].keys).to include('description')
      expect(temple_entry['source'].keys).not_to include('name', 'holiday')
      expect(temple_entry['en'].values).to all(eq(''))
      expect(temple_entry['reference']['name']).to eq('清水寺')
      expect(entries).to include(a_hash_including('type' => 'genres', 'source' => { 'name' => 'パフェ' }))
    end

    it 'omits records with nothing left to translate' do
      genre.update!(name_en: 'Parfait')

      expect(described_class.export).to be_empty
    end
  end

  describe '#import' do
    it 'does not write without apply' do
      result = described_class.new([entry]).import

      expect(result.updates).to eq([["genres##{genre.id}", { 'name_en' => 'Parfait' }]])
      expect(genre.reload.name_en).to be_nil
    end

    it 'writes with apply' do
      described_class.new([entry], apply: true).import

      expect(genre.reload.name_en).to eq('Parfait')
    end

    it 'keeps existing English unless overwrite is set' do
      genre.update!(name_en: 'Edited')

      result = described_class.new([entry], apply: true).import
      expect(genre.reload.name_en).to eq('Edited')
      expect(result.skipped.size).to eq(1)

      described_class.new([entry], apply: true, overwrite: true).import
      expect(genre.reload.name_en).to eq('Parfait')
    end

    it 'skips stale sources, blank drafts, unknown types, fields and records' do
      entries = [
        entry(source: '古いパフェ'),
        entry(draft: ''),
        entry(type: 'users'),
        entry(id: 0),
        entry.merge('en' => { 'id' => '1' })
      ]

      result = described_class.new(entries, apply: true).import

      expect(result.updates).to be_empty
      expect(result.skipped.size).to eq(4)
      expect(genre.reload.name_en).to be_nil
    end

    it 'skips drafts that are not strings' do
      result = described_class.new([entry(draft: ['Parfait']), entry(draft: { 'a' => 'b' })], apply: true).import

      expect(result.skipped.size).to eq(2)
      expect(genre.reload.name_en).to be_nil
    end

    it 'reports an invalid record in check mode too' do
      temple = create(:temple)
      temple.update_column(:description, '') # rubocop:disable Rails/SkipsModelValidations
      broken = { 'type' => 'temples', 'id' => temple.id, 'source' => { 'name' => temple.name }, 'en' => { 'name' => 'X' } }

      expect { described_class.new([broken]).import }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it 'locks the row before checking it when applying' do
      queries = []
      subscriber = ->(*, payload) { queries << payload[:sql] }

      ActiveSupport::Notifications.subscribed(subscriber, 'sql.active_record') do
        described_class.new([entry], apply: true).import
      end

      expect(queries).to include(a_string_matching(/FROM "genres".*FOR UPDATE/))
    end

    it 'rolls everything back when one record fails to save' do
      temple = create(:temple)
      temple.update_column(:description, '') # rubocop:disable Rails/SkipsModelValidations
      broken = { 'type' => 'temples', 'id' => temple.id, 'source' => { 'name' => temple.name }, 'en' => { 'name' => 'X' } }

      expect { described_class.new([entry, broken], apply: true).import }.to raise_error(ActiveRecord::RecordInvalid)
      expect(genre.reload.name_en).to be_nil
    end
  end
end
