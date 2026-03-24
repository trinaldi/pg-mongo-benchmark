class Product < ApplicationRecord
  extend ProductSearchable
  before_validation :normalize_name

  validates :name, presence: true
  validates :normalized_name, presence: true

  private

  def normalize_name
    self.normalized_name = self.class.normalize_string(name) if name.present?
  end

  def self.normalize_string(str)
    str
      .unicode_normalize(:nfd)
      .gsub(/\p{Mn}/, "")
      .downcase
      .strip
  end

  def self.apply_token_filter(scope, token)
    scope.where("normalized_name LIKE ?", "%#{token}%")
  end
end
