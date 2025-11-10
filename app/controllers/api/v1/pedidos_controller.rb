module Api
  module V1
    class PedidosController < ApplicationController
      before_action :set_pedido, only: [:show, :update, :destroy]

      # GET /api/v1/pedidos
      def index
        @pedidos = Pedido.includes(:pedido_items, :produtos).all
        render json: PedidoSerializer.new(@pedidos).serializable_hash
      end

      # GET /api/v1/pedidos/:id
      def show
        render json: PedidoSerializer.new(@pedido).serializable_hash
      end

      # POST /api/v1/pedidos
      def create
        @pedido = Pedido.new(pedido_params)

        if @pedido.save
          # Recalcula e persiste o total após salvar itens aninhados
          novo_total = @pedido.pedido_items.sum(:subtotal)
          @pedido.update_column(:total, novo_total)
          @pedido.reload
          render json: PedidoSerializer.new(@pedido).serializable_hash, status: :created
        else
          render json: { errors: @pedido.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/pedidos/:id
      def update
        if @pedido.update(pedido_params)
          # Garante total consistente após atualizações (inclui nested attributes)
          novo_total = @pedido.pedido_items.sum(:subtotal)
          @pedido.update_column(:total, novo_total)
          @pedido.reload
          render json: PedidoSerializer.new(@pedido).serializable_hash
        else
          render json: { errors: @pedido.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/pedidos/:id
      def destroy
        @pedido.destroy
        head :no_content
      end

      private

      def set_pedido
        @pedido = Pedido.includes(:pedido_items, :produtos).find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Pedido não encontrado' }, status: :not_found
      end

      def pedido_params
        params.require(:pedido).permit(
          :cliente_nome, 
          :cliente_email, 
          :status,
          pedido_items_attributes: [:id, :produto_id, :quantidade, :preco_unitario, :subtotal, :_destroy]
        )
      end
    end
  end
end