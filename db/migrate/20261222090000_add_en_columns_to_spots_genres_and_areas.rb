class AddEnColumnsToSpotsGenresAndAreas < ActiveRecord::Migration[8.1]
  # 英語表示用の列。いずれも nullable の列追加のみ（後方互換）なので、デプロイ時の
  # db:migrate が新リビジョン投入前に走っても古いコードに影響しない。
  # 未設定（NULL / 空文字）の場合は日本語の値にフォールバックする（Localizable#localized）。
  # address_en はジオコーディング（geocoded_by :address）の対象にしない。
  SPOT_TABLES = %i[greenteas temples].freeze

  def change
    SPOT_TABLES.each do |table|
      add_column table, :name_en, :string
      add_column table, :description_en, :text
      add_column table, :address_en, :string
      add_column table, :access_en, :string
      add_column table, :business_hours_en, :string
      add_column table, :holiday_en, :string
    end

    add_column :genres, :name_en, :string
    add_column :areas, :name_en, :string
  end
end
