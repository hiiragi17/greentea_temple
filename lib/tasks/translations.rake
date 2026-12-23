# 手順は docs/translation-guide.md
namespace :translations do
  desc '英語欄が空の項目を JSON に書き出す（OUT=tmp/translations.json）'
  task export: :environment do
    path = ENV.fetch('OUT', 'tmp/translations.json')
    entries = TranslationDrafts.export
    File.write(path, "#{JSON.pretty_generate(entries)}\n")
    puts "#{entries.size} 件を #{path} に書き出しました"
  end

  desc '下訳の JSON を取り込む（FILE=... 。APPLY=1 CONFIRM=<確認コード> で書き込み、OVERWRITE=1 で入力済みも上書き）'
  task import: :environment do
    path = ENV.fetch('FILE') { abort 'FILE=<JSON のパス> を指定してください' }
    apply = ENV['APPLY'] == '1'
    drafts = TranslationDrafts.new(JSON.parse(File.read(path)),
                                   apply: apply, overwrite: ENV['OVERWRITE'] == '1', confirm: ENV['CONFIRM']&.strip)
    begin
      result = drafts.import
    rescue TranslationDrafts::UnconfirmedError => e
      abort e.message
    end

    result.updates.each { |label, changes| puts "更新 #{label}: #{changes.keys.join(', ')}" }
    result.skipped.each { |label, reason| puts "スキップ #{label}: #{reason}" }
    puts "更新 #{result.updates.size} 件 / スキップ #{result.skipped.size} 件"
    puts "確認のみで書き込んでいません。書き込むには APPLY=1 CONFIRM=#{result.code} を付けてください" unless apply
  end
end
