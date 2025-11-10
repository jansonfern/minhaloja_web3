class PedidoItemSerializer
  include JSONAPI::Serializer

  attributes :id, :quantidade, :preco_unitario, :subtotal, :created_at, :updated_at

  belongs_to :pedido
  belongs_to :produto
end