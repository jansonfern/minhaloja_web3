class ProdutoSerializer
  include JSONAPI::Serializer

  attributes :id, :nome, :descricao, :preco, :quantidade_estoque, :created_at, :updated_at
end