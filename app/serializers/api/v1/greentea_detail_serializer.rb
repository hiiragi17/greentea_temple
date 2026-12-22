module Api
  module V1
    class GreenteaDetailSerializer
      include SpotSerializable

      attribute :closed do |obj|
        obj.closed == 1
      end

      attribute :likes_count do |obj, params|
        params[:likes_count] || obj.greentea_likes.size
      end

      attribute :liked_by_current_user do |_obj, params|
        params[:liked_by_current_user] || false
      end

      attribute :genres do |obj|
        SpotPayloads.taxonomies(obj.genres)
      end

      attribute :comments do |obj, params|
        SpotPayloads.comments(obj.greenteacomments, params[:current_user_id])
      end

      attribute :nearby_temples do |obj, params|
        SpotPayloads.nearby(NearbyTempleSerializer, params[:nearby_temples], obj)
      end
    end
  end
end
