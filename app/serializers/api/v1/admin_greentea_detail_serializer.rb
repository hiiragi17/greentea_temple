module Api
  module V1
    # 管理 API 用。公開の詳細契約に翻訳列（*_en）の生の値を足す。
    class AdminGreenteaDetailSerializer < GreenteaDetailSerializer
      attributes(*SpotSerializable::ENGLISH_ATTRIBUTES)
    end
  end
end
