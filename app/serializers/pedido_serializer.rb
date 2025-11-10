class PedidoSerializer
  include JSONAPI::Serializer

  attributes :id, :numero, :status, :total, :cliente_nome, :cliente_email, :created_at, :updated_at

  has_many :pedido_items, serializer: PedidoItemSerializer
  has_many :produtos, through: :pedido_items
end