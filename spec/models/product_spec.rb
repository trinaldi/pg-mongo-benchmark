require 'rails_helper'

RSpec.describe Product, type: :model do
  describe ".search" do
    let!(:agua_sem_gas) { Product.create!(name: "Água sem gás 500ml") }
    let!(:agua_com_gas) { Product.create!(name: "Agua com gás 500ml") }
    let!(:suco)         { Product.create!(name: "Suco de laranja 300ml") }

    it "encontra por substring com acento" do
      expect(Product.search("agua").map(&:name)).to include(
        "Água sem gás 500ml",
        "Agua com gás 500ml"
      )
    end

    it "é case-insensitive" do
      expect(Product.search("AGUA").count).to eq(2)
    end

    it "encontra por substring parcial" do
      expect(Product.search("com g").map(&:name)).to include("Agua com gás 500ml")
    end

    it "não retorna resultado irrelevante" do
      expect(Product.search("cerveja")).to be_empty
    end

    x.report("MongoDB regex:") do
      100.times { ProductMongo.search("com g").to_a }
    end
  end
end
