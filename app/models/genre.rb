class Genre < ApplicationRecord
  include Localizable

  has_many :greentea_genres, dependent: :destroy
  has_many :greenteas, through: :greentea_genres

  validates :name, presence: true

  def self.ransackable_attributes(_auth_object = nil)
    %w[id name name_en]
  end

  def self.ransackable_associations(_auth_object = nil)
    []
  end
end
