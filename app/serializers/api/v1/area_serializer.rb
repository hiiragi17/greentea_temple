module Api
  module V1
    class AreaSerializer
      include JSONAPI::Serializer

      attribute :name do |obj|
        obj.localized(:name)
      end
    end
  end
end
