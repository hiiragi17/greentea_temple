module Api
  module V1
    class TemplesController < BaseController
      include NearbySpotLookup

      def index
        scope = Temple.includes(:areas).ransack(normalize_ransack_params(params[:q])).result(distinct: true).order(:id)
        paginated = paginate(scope).load
        ids = paginated.map(&:id)
        like_counts = TempleLike.where(temple_id: ids).group(:temple_id).count

        render_collection(
          paginated,
          serializer: TempleSerializer,
          root: :temples,
          serializer_params: { like_counts: like_counts }
        )
      end

      def show
        temple = Temple.includes(:areas, templecomments: :user).find(params[:id])
        nearby_greenteas = nearby_greenteas_for(temple)

        render_resource(
          temple,
          serializer: TempleDetailSerializer,
          root: :temple,
          serializer_params: {
            likes_count: temple.temple_likes.size,
            nearby_greenteas: nearby_greenteas,
            liked_by_current_user: liked_by_current_user?(temple.id),
            current_user_id: current_user&.id
          }
        )
      end

      private

      def liked_by_current_user?(temple_id)
        return false unless current_user

        current_user.temple_likes.exists?(temple_id: temple_id)
      end
    end
  end
end
