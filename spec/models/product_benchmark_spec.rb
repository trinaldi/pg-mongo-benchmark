require 'rails_helper'
require 'benchmark'

RSpec.describe Product, :benchmark do
  before(:all) do
    puts "Inserindo 500.000 produtos..."

    words = %w[água suco refrigerante leite café cerveja vinho soda energético chá]
    sizes = %w[200ml 300ml 500ml 1L 2L]
    variants = [ "sem gás", "com gás", "light", "zero", "diet", "gelado" ]
    brands = %w[coca-cola minalba sao-lorenco]

    data = 500_000.times.map do |i|
      name = "#{words.sample.capitalize} #{variants.sample} #{sizes.sample} #{brands.sample} #{i}"
      normalized = name.unicode_normalize(:nfd).gsub(/\p{Mn}/, "").downcase.strip
      now = Time.current.to_fs(:db)
      "(#{ActiveRecord::Base.connection.quote(name)}, #{ActiveRecord::Base.connection.quote(normalized)}, '#{now}', '#{now}')"
    end

    data.each_slice(5_000) do |slice|
      ActiveRecord::Base.connection.execute(
        "INSERT INTO products (name, normalized_name, created_at, updated_at) VALUES #{slice.join(', ')}"
      )
    end

    puts 'Pronto!'
    puts '-------'
    puts "Total: #{Product.count}"
  end

  after(:all) do
    Product.delete_all
  end

  it "compara LIKE na coluna name vs normalized_name" do
    result = Benchmark.bm(40) do |x|
      x.report("Product.search('com g'):") do
        100.times { Product.search("com g").load }
      end
    end

    expect(result).not_to be_empty
  end
end
