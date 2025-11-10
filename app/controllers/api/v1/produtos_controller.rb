module Api
  module V1
    class ProdutosController < ApplicationController
      before_action :set_produto, only: [:show, :update, :destroy]

      # GET /api/v1/produtos
      def index
        @produtos = Produto.all
        render json: ProdutoSerializer.new(@produtos).serializable_hash
      end

      # GET /api/v1/produtos/:id
      def show
        render json: ProdutoSerializer.new(@produto).serializable_hash
      end

      # POST /api/v1/produtos
      def create
        @produto = Produto.new(produto_params)

        if @produto.save
          render json: ProdutoSerializer.new(@produto).serializable_hash, status: :created
        else
          render json: { errors: @produto.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/produtos/:id
      def update
        if @produto.update(produto_params)
          render json: ProdutoSerializer.new(@produto).serializable_hash
        else
          render json: { errors: @produto.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/produtos/:id
      def destroy
        @produto.destroy
        head :no_content
      end

      private

      def set_produto
        @produto = Produto.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Produto não encontrado' }, status: :not_found
      end

      def produto_params
        params.require(:produto).permit(:nome, :descricao, :preco, :quantidade_estoque)
      end
    end
  end
end