module Api
  module V1
    class RootController < ApplicationController
      # GET /api/v1
      def index
        render json: {
          status: 'ok',
          name: 'Minha Loja API',
          version: 'v1'
        }
      end
    end
  end
end