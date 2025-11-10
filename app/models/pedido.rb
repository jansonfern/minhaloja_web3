class Pedido < ApplicationRecord
  has_many :pedido_items, dependent: :destroy
  has_many :produtos, through: :pedido_items
  accepts_nested_attributes_for :pedido_items, allow_destroy: true

  validates :numero, presence: true, uniqueness: true
  validates :status, presence: true
  validates :total, presence: true, numericality: { greater_than_or_equal_to: 0 }

  before_validation :gerar_numero, on: :create
  before_save :calcular_total

  private

  def gerar_numero
    self.numero = "PED-#{Time.current.to_i}-#{SecureRandom.hex(4)}"
  end

  def calcular_total
    self.total = pedido_items.sum(:subtotal)
  end
end