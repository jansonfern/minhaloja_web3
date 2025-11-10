# API de Loja Rails

Uma API RESTful completa para gerenciamento de produtos e pedidos, desenvolvida com Ruby on Rails.

## Funcionalidades

- **Gerenciamento de Produtos**: CRUD completo para produtos com controle de estoque
- **Gerenciamento de Pedidos**: Criação e gestão de pedidos com itens
- **Relacionamentos**: Produtos associados a pedidos através de itens de pedido
- **Serialização JSON**: Respostas formatadas no padrão JSON:API
- **Validações**: Validações de dados robustas nos modelos

## Pré-requisitos

- Ruby 3.4+ 
- Rails 7.1+
- SQLite3
- Bundler

## Instalação

1. Clone o repositório:
```bash
git clone <url-do-repositorio>
cd minha_loja_api_fixed
```

2. Instale as dependências:
```bash
bundle install
```

3. Configure o banco de dados:
```bash
bundle exec rails db:create
bundle exec rails db:migrate
```

4. Inicie o servidor:
```bash
bundle exec rails server -p 3000
```

## Documentação da API

### Base URL
```
http://localhost:3000/api/v1
```

### Endpoints de Produtos

#### Listar todos os produtos
```http
GET /api/v1/produtos
```

#### Criar um produto
```http
POST /api/v1/produtos
Content-Type: application/json

{
  "produto": {
    "nome": "Produto Exemplo",
    "descricao": "Descrição do produto",
    "preco": 29.99,
    "quantidade_estoque": 100
  }
}
```

#### Buscar produto por ID
```http
GET /api/v1/produtos/:id
```

#### Atualizar produto
```http
PATCH /api/v1/produtos/:id
Content-Type: application/json

{
  "produto": {
    "nome": "Produto Atualizado",
    "preco": 39.99
  }
}
```

#### Deletar produto
```http
DELETE /api/v1/produtos/:id
```

### Endpoints de Pedidos

#### Listar todos os pedidos
```http
GET /api/v1/pedidos
```

#### Criar um pedido simples
```http
POST /api/v1/pedidos
Content-Type: application/json

{
  "pedido": {
    "cliente_nome": "João Silva",
    "cliente_email": "joao@example.com",
    "status": "pendente"
  }
}
```

#### Criar um pedido com itens
```http
POST /api/v1/pedidos
Content-Type: application/json

{
  "pedido": {
    "cliente_nome": "Maria Souza",
    "cliente_email": "maria@example.com",
    "status": "pendente",
    "pedido_items_attributes": [
      {
        "produto_id": 1,
        "quantidade": 2,
        "preco_unitario": 29.99,
        "subtotal": 59.98
      }
    ]
  }
}
```

#### Buscar pedido por ID
```http
GET /api/v1/pedidos/:id
```

#### Atualizar pedido
```http
PATCH /api/v1/pedidos/:id
Content-Type: application/json

{
  "pedido": {
    "status": "processando"
  }
}
```

#### Deletar pedido
```http
DELETE /api/v1/pedidos/:id
```

## Estrutura dos Dados

### Modelo Produto
```json
{
  "id": 1,
  "nome": "Nome do Produto",
  "descricao": "Descrição",
  "preco": 29.99,
  "quantidade_estoque": 100,
  "created_at": "2024-01-01T00:00:00.000Z",
  "updated_at": "2024-01-01T00:00:00.000Z"
}
```

### Modelo Pedido
```json
{
  "id": 1,
  "numero": "PED-1234567890-abcd1234",
  "status": "pendente",
  "total": 59.98,
  "cliente_nome": "João Silva",
  "cliente_email": "joao@example.com",
  "created_at": "2024-01-01T00:00:00.000Z",
  "updated_at": "2024-01-01T00:00:00.000Z",
  "relationships": {
    "pedido_items": [...],
    "produtos": [...]
  }
}
```

### Modelo PedidoItem
```json
{
  "id": 1,
  "quantidade": 2,
  "preco_unitario": 29.99,
  "subtotal": 59.98,
  "created_at": "2024-01-01T00:00:00.000Z",
  "updated_at": "2024-01-01T00:00:00.000Z",
  "relationships": {
    "pedido": {...},
    "produto": {...}
  }
}
```

## Status de Resposta

- `200 OK`: Sucesso na listagem ou atualização
- `201 Created`: Sucesso na criação
- `204 No Content`: Sucesso na exclusão
- `422 Unprocessable Entity`: Erro de validação
- `404 Not Found`: Recurso não encontrado

## Testando a API

Você pode testar a API usando:
- **cURL**: Linha de comando
- **Postman**: Interface gráfica
- **PowerShell**: `Invoke-RestMethod` no Windows

### Exemplo com PowerShell:
```powershell
# Listar produtos
Invoke-RestMethod -Uri "http://localhost:3000/api/v1/produtos" -Method GET

# Criar produto
Invoke-RestMethod -Uri "http://localhost:3000/api/v1/produtos" -Method POST `
  -Body '{"produto":{"nome":"Produto Teste","preco":29.99,"quantidade_estoque":10}}' `
  -ContentType "application/json"
```

## Autenticação

- A API não exige autenticação para desenvolvimento e testes locais.
- Todos os endpoints descritos acima estão acessíveis sem token.
- Caso futuramente seja habilitada autenticação, será documentada na seção de "Segurança" e nos exemplos de teste.

## Endpoint de CEP (Integração Externa)

Consulta de endereço por CEP usando o serviço público ViaCEP, com timeout, retries e fallback.

```http
GET /api/v1/ceps/:cep
```

Parâmetros:
- `:cep`: CEP com 8 dígitos (aceita formatado, ex.: `01310-100`)

Exemplo (PowerShell):
```powershell
Invoke-RestMethod -Uri "http://localhost:3000/api/v1/ceps/01310100" -Method GET
```

Resposta de sucesso (exemplo):
```json
{
  "status": "success",
  "data": {
    "cep": "01310-100",
    "logradouro": "Avenida Paulista",
    "bairro": "Bela Vista",
    "cidade": "São Paulo",
    "uf": "SP",
    "ibge": "3550308",
    "ddd": "11",
    "siafi": "7107",
    "fonte": "ViaCEP"
  }
}
```

Possíveis erros:
- `400 Bad Request`: CEP inválido (deve conter 8 dígitos numéricos)
- `422 Unprocessable Entity`: CEP não encontrado
- `500 Internal Server Error`: Falha interna na consulta

Notas de resiliência:
- Timeout: 5s; Retries com backoff exponencial para status `429/5xx`
- Fallback: Quando o serviço externo está indisponível, retorna dados genéricos com aviso

## Documentação (OpenAPI)

- Arquivo OpenAPI: `openapi.yaml` na raiz do projeto
- Rota auxiliar:
  - `GET /openapi.yaml`

Observação: Para visualizar em Swagger UI, utilize uma ferramenta externa (por exemplo,
importar `openapi.yaml` no Postman/Insomnia, ou servir um Swagger UI fora do projeto).
Este repositório mantém apenas o contrato OpenAPI, sem página HTML de documentação.

##  Como rodar localmente (resumo)

1) Instalar dependências: `bundle install`
2) Migrar banco: `bundle exec rails db:migrate`
3) Iniciar servidor: `bundle exec rails server -p 3000`

Dicas no Windows:
- Se aparecer "A server is already running" remova `tmp/pids/server.pid` e reinicie.
- Acesse a API em `http://127.0.0.1:3000` ou `http://localhost:3000`.

## Configurações

### Banco de Dados
- SQLite3 para desenvolvimento
- Arquivo: `storage/development.sqlite3`

### Gemas Principais
- `rails (~> 7.1.0)`
- `sqlite3 (~> 1.7.3)`
- `jsonapi-serializer (~> 2.2.0)`


