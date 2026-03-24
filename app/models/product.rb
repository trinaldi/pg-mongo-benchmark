class Product < ApplicationRecord
  before_validation :normalize_name

  validates :name, presence: true
  validates :normalized_name, presence: true


  def self.search(query)
    tokens = normalize_string(query).split

    tokens.reduce(all) do |rel, token|
      rel.where("normalized_name LIKE ?", "%#{token}%")
    end.limit(10)
  end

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
end
