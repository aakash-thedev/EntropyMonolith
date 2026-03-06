Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  namespace :api do
    namespace :v1 do
      post 'attacks', to: 'attacks#create'
      post 'attacks/dummy_victim', to: 'attacks#dummy_victim'
      post 'attacks/dummy_victim_2', to: 'attacks#dummy_victim_2'
      resources :test_sessions, only: [:index, :show, :create, :update, :destroy] do
      post 'clear_logs', on: :member
    end
    end
  end

  # Defines the root path route ("/")
  # root "articles#index"
end
