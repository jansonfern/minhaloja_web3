class Produto < ApplicationRecord
  has_many :pedido_items, dependent: :destroy
  has_many :pedidos, through: :pedido_items

  validates :nome, presence: true
  validates :preco, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :quantidade_estoque, presence: true, numericality: { greater_than_or_equal_to: 0 }
end