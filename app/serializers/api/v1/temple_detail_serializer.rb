module Api
  module V1
    class TempleDetailSerializer
      include SpotSerializable

      attribute :likes_count do |obj, params|
        params[:likes_count] || obj.temple_likes.size
      end

      attribute :liked_by_current_user do |_obj, params|
        params[:liked_by_current_user] || false
      end

      attribute :areas do |obj|
        SpotPayloads.taxonomies(obj.areas)
      end

      attribute :comments do |obj, params|
        SpotPayloads.comments(obj.templecomments, params[:current_user_id])
      end

      attribute :nearby_greenteas do |obj, params|
        SpotPayloads.nearby(NearbyGreenteaSerializer, params[:nearby_greenteas], obj)
      end
    end
  end
end
