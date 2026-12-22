# 現在の I18n.locale に応じて `<属性>_<locale>` 列の値を返す。
# 翻訳列が無い・空の場合は日本語（素の列）にフォールバックする。
# 例: I18n.with_locale(:en) { greentea.localized(:name) } # => name_en.presence || name
module Localizable
  extend ActiveSupport::Concern

  def localized(attribute)
    base = self[attribute]
    return base if I18n.locale == I18n.default_locale

    translated_column = "#{attribute}_#{I18n.locale}"
    return base unless has_attribute?(translated_column)

    self[translated_column].presence || base
  end
end
