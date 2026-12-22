module Api
  module V1
    # 抹茶店 / 神社の一覧・詳細 serializer で共通のスポット属性。
    # 翻訳対象の列（name / description / address / access ...）をここ 1 か所で宣言する。
    module SpotSerializable
      SPOT_ATTRIBUTES = %i[
        name description address access phone_number business_hours holiday
        homepage latitude longitude img
      ].freeze

      def self.included(base)
        base.include JSONAPI::Serializer
        base.attributes(*SPOT_ATTRIBUTES)
      end
    end
  end
end
