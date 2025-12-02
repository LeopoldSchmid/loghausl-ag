Rails.application.routes.draw do
  # Exercises
  resources :exercises, only: [:index, :show]
  
  # Speech-to-Text
  post 'speech/parse', to: 'speech#parse'
  post 'workout_logs/:workout_log_id/speech_sets', to: 'speech#create_sets'

  # Workout Logs
  resources :workout_logs, only: [:index, :new, :create, :show] do
    member do
      post :finish
    end
    resources :logged_sets, only: [:create, :destroy]
  end

  # Training Cycles & Programs
  resources :training_cycles, only: [:index, :new, :create, :show]

  # Template Builder
  resources :template_builder, path: 'templates' do
    member do
      patch :update_schema
      post :add_week
      post :add_day
      post :add_exercise
    end
  end

  # Exercise Search API
  get 'exercises/search', to: 'exercises#search'

  # Stats
  resources :stats, only: [:index]

  # Authentication routes
  get "signup", to: "registrations#new"
  post "signup", to: "registrations#create"
  
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"
  
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "pages#home"
end
