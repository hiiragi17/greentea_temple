module Api
  module V1
    # 近隣スポット（抹茶店 / 神社）の共通属性。distance_meters は整数（メートル）。
    module NearbySpotSerializable
      def self.included(base)
        base.include JSONAPI::Serializer
        base.attribute(:name) { |obj| obj.localized(:name) }
        base.attributes :latitude, :longitude

        base.attribute :distance_meters do |obj, params|
          NearbySpotSerializable.distance_meters(obj, params[:origin])
        end
      end

      def self.distance_meters(obj, origin)
        return (obj.distance.to_f * 1000).round if obj.respond_to?(:distance) && obj.distance
        return unless origin && origin[0] && origin[1] && obj.latitude && obj.longitude

        origin_point = Geokit::LatLng.new(origin[0], origin[1])
        target = Geokit::LatLng.new(obj.latitude, obj.longitude)
        (origin_point.distance_to(target, units: :kms) * 1000).round
      end
    end
  end
end
