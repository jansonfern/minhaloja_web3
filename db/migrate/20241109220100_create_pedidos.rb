class CreatePedidos < ActiveRecord::Migration[7.1]
  def change
    create_table :pedidos do |t|
      t.string :numero, null: false
      t.string :status, null: false, default: 'pendente'
      t.decimal :total, precision: 10, scale: 2, null: false, default: 0.0
      t.string :cliente_nome
      t.string :cliente_email

      t.timestamps
    end

    add_index :pedidos, :numero, unique: true
    add_index :pedidos, :status
  end
end