# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2024_11_09_220200) do
  create_table "pedido_items", force: :cascade do |t|
    t.integer "pedido_id", null: false
    t.integer "produto_id", null: false
    t.integer "quantidade", null: false
    t.decimal "preco_unitario", precision: 10, scale: 2, null: false
    t.decimal "subtotal", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pedido_id", "produto_id"], name: "index_pedido_items_on_pedido_id_and_produto_id"
    t.index ["pedido_id"], name: "index_pedido_items_on_pedido_id"
    t.index ["produto_id"], name: "index_pedido_items_on_produto_id"
  end

  create_table "pedidos", force: :cascade do |t|
    t.string "numero", null: false
    t.string "status", default: "pendente", null: false
    t.decimal "total", precision: 10, scale: 2, default: "0.0", null: false
    t.string "cliente_nome"
    t.string "cliente_email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["numero"], name: "index_pedidos_on_numero", unique: true
    t.index ["status"], name: "index_pedidos_on_status"
  end

  create_table "produtos", force: :cascade do |t|
    t.string "nome", null: false
    t.text "descricao"
    t.decimal "preco", precision: 10, scale: 2, null: false
    t.integer "quantidade_estoque", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["nome"], name: "index_produtos_on_nome"
  end

  add_foreign_key "pedido_items", "pedidos"
  add_foreign_key "pedido_items", "produtos"
end
