module Api
  module V1
    # 抹茶店 / 神社の一覧・詳細 serializer で共通のスポット属性。
    # 翻訳対象の列（name / description / address / access ...）をここ 1 か所で宣言する。
    module SpotSerializable
      SPOT_ATTRIBUTES = %i[
        name description address access phone_number business_hours holiday
        homepage latitude longitude img
      ].freeze
      # ?locale に応じて翻訳列（*_en）の値へ切り替える属性。
      TRANSLATABLE_ATTRIBUTES = %i[name description address access business_hours holiday].freeze
      ENGLISH_ATTRIBUTES = TRANSLATABLE_ATTRIBUTES.map { |name| :"#{name}_en" }.freeze

      def self.included(base)
        base.include JSONAPI::Serializer
        SPOT_ATTRIBUTES.each do |name|
          next base.attribute(name) unless TRANSLATABLE_ATTRIBUTES.include?(name)

          base.attribute(name) { |obj| obj.localized(name) }
        end
      end
    end
  end
end
