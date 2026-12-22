module Api
  module V1
    class TempleSerializer
      include SpotSerializable

      attribute :areas do |obj|
        SpotPayloads.taxonomies(obj.areas)
      end

      attribute :likes_count do |obj, params|
        params[:like_counts]&.fetch(obj.id, 0) || 0
      end
    end
  end
end
