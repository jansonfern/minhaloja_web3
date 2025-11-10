module Api
  module V1
    class CepsController < ApplicationController
      before_action :validar_cep, only: [:show]

      # GET /api/v1/ceps/:cep
      def show
        service = CepService.new
        resultado = service.consultar_cep(params[:cep])
        
        if resultado[:success]
          render json: {
            status: 'success',
            data: resultado[:data],
            warning: resultado[:warning]
          }.compact, status: :ok
        else
          render json: {
            status: 'error',
            message: resultado[:error]
          }, status: :unprocessable_entity
        end
      rescue StandardError => e
        Rails.logger.error "Erro no controller de CEP: #{e.message}"
        render json: {
          status: 'error',
          message: 'Erro interno ao processar consulta de CEP'
        }, status: :internal_server_error
      end

      private

      def validar_cep
        cep = params[:cep].to_s
        
        # Remove caracteres não numéricos
        cep_limpo = cep.gsub(/\D/, '')
        
        # Valida se tem 8 dígitos
        unless cep_limpo.match?(/^\d{8}$/)
          render json: {
            status: 'error',
            message: 'CEP inválido. Deve conter 8 dígitos numéricos.'
          }, status: :bad_request and return
        end
        
        # Atualiza o parâmetro com o CEP limpo
        params[:cep] = cep_limpo
      end
    end
  end
end