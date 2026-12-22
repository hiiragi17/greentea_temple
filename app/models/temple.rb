class Temple < ApplicationRecord
  include Localizable

  has_many :temple_areas, dependent: :destroy
  has_many :areas, through: :temple_areas
  has_many :temple_likes, dependent: :destroy
  has_many :users, through: :temple_likes
  has_many :templecomments, dependent: :destroy
  # モデルルートに含まれる polymorphic な RouteSpot。神社削除時に孤立行が残ると
  # RouteDetailSerializer が spottable=nil を参照して 500 になるため一緒に削除する。
  has_many :route_spots, as: :spottable, dependent: :destroy

  validates :name, presence: true
  validates :description, presence: true

  geocoded_by :address
  after_validation :geocode, if: :address_changed?

  acts_as_mappable default_units: :kms,
                   default_formula: :sphere,
                   distance_field_name: :distance,
                   lat_column_name: :latitude,
                   lng_column_name: :longitude

  def get_distance(latitude, longitude)
    point = Geokit::LatLng.new(latitude, longitude)
    distance = distance_to(point) * 1000
    distance.round(-1)
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[name description address access name_en description_en address_en access_en]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[areas temple_areas]
  end
end
