class ProductMongo
  include Mongoid::Document
  extend ProductSearchable

  field :name, type: String
  field :normalized_name, type: String

  before_validation :set_normalized_name
  validates :name, presence: true

  index({ normalized_name: 1 })

  def self.none
    where(id: nil)
  end

  private

  def set_normalized_name
    self.normalized_name = self.class.normalize_string(name) if name.present?
  end

  def self.apply_token_filter(scope, token)
    scope.where(normalized_name: /#{Regexp.escape(token)}/i)
  end
end
