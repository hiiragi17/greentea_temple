module Api
  module V1
    class GenreSerializer
      include JSONAPI::Serializer

      attribute :name do |obj|
        obj.localized(:name)
      end
    end
  end
end
