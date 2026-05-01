Rails.application.routes.draw do
  get 'dashboard/index'
  get 'home/index'

  get 'up' => 'rails/health#show', as: :rails_health_check

  devise_for :users, controllers: {
    registrations: 'users/registrations',
    omniauth_callbacks: 'users/omniauth_callbacks'
  }

  if Rails.env.development?
    mount LetterOpenerWeb::Engine, at: '/letter_opener'
  end

  authenticated :user do
    root to: 'dashboard#index', as: :authenticated_root

    # Proteção de infraestrutura: O painel de jobs não pode ficar exposto.
    # Nota: Em um cenário real de produção, restrinja isso a um atributo de admin.
    # Exemplo: authenticated :user, ->(user) { user.admin? } do
    mount MissionControl::Jobs::Engine, at: '/jobs'
  end

  # Defines the root path route ("/")
  root 'home#index'

  resources :ai_tests, only: [:create, :index, :show]
end
