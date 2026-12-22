module Api
  module V1
    # 詳細 serializer に埋め込む入れ子ペイロードの組み立て。
    # 抹茶店 / 神社で同形のため共通化している。
    module SpotPayloads
      module_function

      # ジャンル / エリアの { id:, name: } 配列
      def taxonomies(records)
        records.map { |record| { id: record.id, name: record.localized(:name) } }
      end

      def comments(comments, current_user_id)
        comments.sort_by(&:created_at).map do |comment|
          {
            id: comment.id,
            body: comment.body,
            created_at: comment.created_at,
            owned_by_current_user: current_user_id.present? && comment.user_id == current_user_id,
            user: { id: comment.user_id, name: comment.user&.name }
          }
        end
      end

      # nearby_serializer: NearbyGreenteaSerializer / NearbyTempleSerializer
      # origin_spot: 距離の基点（緯度経度を持つ Greentea / Temple）
      def nearby(nearby_serializer, records, origin_spot)
        serializer_params = {}
        serializer_params[:origin] = [origin_spot.latitude, origin_spot.longitude] if origin_spot.latitude && origin_spot.longitude
        serialized = nearby_serializer.new(records || [], params: serializer_params).serializable_hash[:data] || []
        serialized.map { |d| { id: d[:id].to_i, **d[:attributes] } }
      end
    end
  end
end
