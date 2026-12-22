module Api
  module V1
    # 詳細レスポンスに含める近隣スポット（半径 1.5km 以内・近い順）の検索。
    # 公開用・管理用コントローラーで同一処理だったため共通化している。
    module NearbySpotLookup
      NEARBY_RADIUS_KM = 1.5

      private

      def nearby_temples_for(greentea)
        nearby_spots(Temple, greentea)
      end

      def nearby_greenteas_for(temple)
        nearby_spots(Greentea, temple)
      end

      def nearby_spots(model, origin_spot)
        return [] unless origin_spot.latitude && origin_spot.longitude

        origin = [origin_spot.latitude, origin_spot.longitude]
        model.within(NEARBY_RADIUS_KM, origin: origin).by_distance(origin: origin)
      end
    end
  end
end
