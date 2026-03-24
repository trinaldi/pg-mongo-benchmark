require 'rails_helper'
require 'benchmark'

RSpec.describe Product, :benchmark do
  before(:all) do
    puts "Inserindo 500.000 produtos no PostgreSQL..."

    words = %w[água suco refrigerante leite café cerveja vinho soda energético chá]
    sizes = %w[200ml 300ml 500ml 1L 2L]
    variants = [ "sem gás", "com gás", "light", "zero", "diet", "gelado" ]
    brands = %w[coca-cola minalba sao-lorenco]

    data_pg = 500_000.times.map do |i|
      name = "#{words.sample.capitalize} #{variants.sample} #{sizes.sample} #{brands.sample} #{i}"
      normalized = name.unicode_normalize(:nfd).gsub(/\p{Mn}/, "").downcase.strip
      now = Time.current.to_fs(:db)
      "(#{ActiveRecord::Base.connection.quote(name)}, #{ActiveRecord::Base.connection.quote(normalized)}, '#{now}', '#{now}')"
    end

    data_pg.each_slice(5_000) do |slice|
      ActiveRecord::Base.connection.execute(
        "INSERT INTO products (name, normalized_name, created_at, updated_at) VALUES #{slice.join(', ')}"
      )
    end

    puts 'Pronto!'
    puts '-------'
    puts "Total: #{Product.count}"

    puts "Inserindo 500.000 produtos no MongoDB..."
    data = 500_000.times.map do |i|
      name = "#{words.sample.capitalize} #{variants.sample} #{sizes.sample} #{brands.sample} #{i}"
      normalized = name.unicode_normalize(:nfd).gsub(/\p{Mn}/, "").downcase.strip
      now = Time.current

      { name: name, normalized_name: normalized, created_at: now, updated_at: now }
    end

    data.each_slice(5_000) do |slice|
      ProductMongo.collection.insert_many(slice)
    end

    puts "Pronto!"
    puts "-------"
    puts "Total: #{ProductMongo.count}"
  end

  after(:all) do
    Product.delete_all
    ProductMongo.delete_all
  end

  it "compara LIKE na coluna name vs normalized_name" do
    result = Benchmark.bm(40) do |x|
      x.report("Product.search('com g'):") do
        100.times { Product.search("com g").to_a }
      end
    end

    expect(result).not_to be_empty
  end

  it "compara token search no MongoDB" do
    result = Benchmark.bm(40) do |x|
      x.report("ProductMongo.search('com g'):") do
        100.times { ProductMongo.search("com g").to_a }
      end
    end

    expect(result).not_to be_empty
  end
end
