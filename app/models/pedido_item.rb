class PedidoItem < ApplicationRecord
  belongs_to :pedido
  belongs_to :produto

  validates :quantidade, presence: true, numericality: { greater_than: 0 }
  validates :preco_unitario, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :subtotal, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Defina primeiro o preço unitário (pode vir do produto) e só então calcule o subtotal.
  before_validation :definir_preco_unitario
  before_validation :calcular_subtotal

  private

  def calcular_subtotal
    self.subtotal = quantidade * preco_unitario if quantidade && preco_unitario
  end

  def definir_preco_unitario
    self.preco_unitario ||= produto.preco if produto
  end
end