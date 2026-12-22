module Api
  module V1
    class GreenteaSerializer
      include SpotSerializable

      attribute :closed do |obj|
        obj.closed == 1
      end

      attribute :genres do |obj|
        SpotPayloads.taxonomies(obj.genres)
      end

      attribute :likes_count do |obj, params|
        params[:like_counts]&.fetch(obj.id, 0) || 0
      end
    end
  end
end
