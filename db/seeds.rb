# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# db/seeds.rb
words = %w[água suco refrigerante leite café cerveja vinho soda energético chá]
sizes = %w[200ml 300ml 500ml 1L 2L]
variants = %w[gelado sem\ gás com\ gás light zero diet]

10_000.times do
  name = "#{words.sample.capitalize} #{variants.sample} #{sizes.sample}"
  Product.create!(name: name)
end

puts "#{Product.count} produtos criados"
