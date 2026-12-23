# 英語欄（*_en）の下訳を、JSON ファイル経由で出し入れする。
# 翻訳そのものは行わない（外部 API は呼ばない）。手順と表記ルールは docs/translation-guide.md。
class TranslationDrafts
  SPOT_FIELDS = %w[name description address access business_hours holiday].freeze
  TARGETS = {
    'greenteas' => [Greentea, SPOT_FIELDS],
    'temples' => [Temple, SPOT_FIELDS],
    'genres' => [Genre, %w[name]],
    'areas' => [Area, %w[name]]
  }.freeze

  Result = Struct.new(:updates, :skipped, keyword_init: true)

  # 日本語があって英語が空の欄を持つレコードだけを返す。
  def self.export
    TARGETS.flat_map do |type, (model, fields)|
      model.order(:id).filter_map { |record| entry_for(type, record, fields) }
    end
  end

  def self.entry_for(type, record, fields)
    missing = fields.select { |field| record[field].present? && record["#{field}_en"].blank? }
    return if missing.empty?

    {
      'type' => type,
      'id' => record.id,
      # 訳すときの手がかり。取り込みでは使わない。
      'reference' => { 'name' => record.name, 'homepage' => record.try(:homepage) }.compact,
      'source' => missing.index_with { |field| record[field] },
      'en' => missing.index_with { '' }
    }
  end
  private_class_method :entry_for

  # apply: false（既定）は DB を書き換えず、何が起きるかだけを返す。
  # overwrite: false（既定）は、管理画面で直した英語を上書きしない。
  def initialize(entries, apply: false, overwrite: false)
    @entries = entries
    @apply = apply
    @overwrite = overwrite
  end

  def import
    @result = Result.new(updates: [], skipped: [])
    ActiveRecord::Base.transaction { @entries.each { |entry| import_entry(entry) } }
    @result
  end

  private

  def import_entry(entry)
    label = "#{entry['type']}##{entry['id']}"
    model, fields = TARGETS[entry['type']]
    # 行ロックを取ってから判定し、判定から書き込みまでの間に他の更新が入らないようにする。
    scope = @apply ? model&.lock : model
    record = scope&.find_by(id: entry['id'])
    return skip(label, 'レコードがありません') unless record

    changes = changes_for(label, record, fields, entry)
    return if changes.empty?

    # 確認のみでも検証し、書き込みで失敗するレコードを先に見つける。
    record.assign_attributes(changes)
    record.validate!
    record.save! if @apply
    @result.updates << [label, changes]
  end

  def changes_for(label, record, fields, entry)
    entry.fetch('en').each_with_object({}) do |(field, text), changes|
      next if text.blank?

      reason = rejection(record, fields, field, text, entry.fetch('source'))
      next skip("#{label} #{field}", reason) if reason

      changes["#{field}_en"] = text
    end
  end

  def rejection(record, fields, field, text, source)
    return '対象外の項目です' unless fields.include?(field)
    return '訳が文字列ではありません' unless text.is_a?(String)
    return '出力後に日本語が変わっています' unless record[field] == source[field]

    '英語が入力済みです' if record["#{field}_en"].present? && !@overwrite
  end

  def skip(label, reason)
    @result.skipped << [label, reason]
    nil
  end
end
