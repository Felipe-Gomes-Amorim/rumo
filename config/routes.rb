Rails.application.routes.draw do
  resource :session
  resource :registration, only: %i[new create]
  resources :passwords, param: :token
  # Key results live inside an objective: /objectives/1/key_results/new.
  # They are listed on the objective page, so there is no index or show of their own.
  resources :objectives do
    resources :key_results, except: %i[ index show ]
  end

  # /key_results/2/check_ins/new instead of nesting three levels deep (the Rails routing
  # guide recommends at most one level); the key result already knows its objective.
  resources :key_results, only: [] do
    resources :check_ins, only: %i[ new create ]
  end

  # /admin/teams and /admin/users, handled by Admin::TeamsController and Admin::UsersController.
  namespace :admin do
    resources :teams, except: :show
    resources :users, only: %i[ index edit update ]
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "pages#home"
end
