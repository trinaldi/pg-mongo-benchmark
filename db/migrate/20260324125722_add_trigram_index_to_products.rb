class AddTrigramIndexToProducts < ActiveRecord::Migration[8.0]
  def up
    enable_extension 'pg_trgm'
    add_index :products, :normalized_name,
              using: :gin,
              opclass: :gin_trgm_ops,
              name: 'index_products_on_normalized_name_trigram'
  end

  def down
    remove_index :products, name: 'index_products_on_normalized_name_trigram'
  end
end
