require 'rails_helper'

RSpec.describe TranslationDrafts do
  let!(:genre) { Genre.create!(name: 'パフェ') }

  def entry(draft: 'Parfait', source: 'パフェ', type: 'genres', id: genre.id)
    { 'type' => type, 'id' => id, 'source' => { 'name' => source }, 'en' => { 'name' => draft } }
  end

  # check で出た確認コードを指定して書き込む。
  def apply!(entries, **options)
    code = described_class.new(entries, **options).import.code
    described_class.new(entries, apply: true, confirm: code, **options).import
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
      apply!([entry])

      expect(genre.reload.name_en).to eq('Parfait')
    end

    it 'refuses to apply without the code from check' do
      [nil, '', 'wrong'].each do |confirm|
        expect { described_class.new([entry], apply: true, confirm: confirm).import }
          .to raise_error(described_class::UnconfirmedError)
      end
      expect(genre.reload.name_en).to be_nil
    end

    it 'skips repeated entries the same way in check and apply' do
      entries = [entry, entry(draft: 'Sundae', id: genre.id.to_s)]

      result = apply!(entries, overwrite: true)

      expect(result.skipped.size).to eq(1)
      expect(genre.reload.name_en).to eq('Parfait')
    end

    it 'refuses drafts that differ from the checked ones' do
      code = described_class.new([entry]).import.code

      expect { described_class.new([entry(draft: 'Sundae')], apply: true, confirm: code).import }
        .to raise_error(described_class::UnconfirmedError)
      expect(genre.reload.name_en).to be_nil
    end

    it 'refuses to apply when the English to be overwritten changed after check' do
      genre.update!(name_en: 'Old')
      code = described_class.new([entry], overwrite: true).import.code
      genre.update!(name_en: 'Edited in admin')

      expect { described_class.new([entry], apply: true, overwrite: true, confirm: code).import }
        .to raise_error(described_class::UnconfirmedError)
      expect(genre.reload.name_en).to eq('Edited in admin')
    end

    it 'keeps existing English unless overwrite is set' do
      genre.update!(name_en: 'Edited')

      result = apply!([entry])
      expect(genre.reload.name_en).to eq('Edited')
      expect(result.skipped.size).to eq(1)

      apply!([entry], overwrite: true)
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

      result = apply!(entries)

      expect(result.updates).to be_empty
      expect(result.skipped.size).to eq(4)
      expect(genre.reload.name_en).to be_nil
    end

    it 'skips drafts that are not strings' do
      result = apply!([entry(draft: ['Parfait']), entry(draft: { 'a' => 'b' })])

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
        expect { described_class.new([entry], apply: true).import }.to raise_error(described_class::UnconfirmedError)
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
