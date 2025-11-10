Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Documentação da API (somente contrato OpenAPI)
  # Servir arquivos estáticos da documentação
  get 'openapi.yaml', to: redirect('/openapi.yaml')

  # API routes
  namespace :api do
    namespace :v1 do
      resources :produtos
      resources :pedidos
      
      # Rota para consulta de CEP
      get 'ceps/:cep', to: 'ceps#show'

      # Rota raiz do namespace v1
      get '/', to: 'root#index'
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
