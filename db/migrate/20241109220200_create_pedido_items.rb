class CreatePedidoItems < ActiveRecord::Migration[7.1]
  def change
    create_table :pedido_items do |t|
      t.references :pedido, null: false, foreign_key: true
      t.references :produto, null: false, foreign_key: true
      t.integer :quantidade, null: false
      t.decimal :preco_unitario, precision: 10, scale: 2, null: false
      t.decimal :subtotal, precision: 10, scale: 2, null: false

      t.timestamps
    end

    add_index :pedido_items, [:pedido_id, :produto_id]
  end
end