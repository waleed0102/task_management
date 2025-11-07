Rails.application.routes.draw do
  devise_for :users

  # Health check endpoint
  get "up" => "rails/health#show", as: :rails_health_check

  # API Routes
  namespace :api do
    # API v1
    namespace :v1 do
      # Route concern for commentable resources
      concern :commentable do
        resources :comments, only: [ :index, :create, :destroy ]
      end

      # Tasks resource with nested comments and custom actions
      resources :tasks, concerns: :commentable do
        member do
          post :assign      # POST /api/v1/tasks/:id/assign
          post :complete    # POST /api/v1/tasks/:id/complete
          get :export       # GET /api/v1/tasks/:id/export
        end

        collection do
          get :dashboard    # GET /api/v1/tasks/dashboard
          get :overdue      # GET /api/v1/tasks/overdue
        end
      end
    end

    # API v2 namespace (placeholder for future versions)
    namespace :v2 do
      # Future API version endpoints
    end
  end

  # Mount Sidekiq web interface (for monitoring)
  # Uncomment to enable Sidekiq web UI
  # require 'sidekiq/web'
  # mount Sidekiq::Web => '/sidekiq'

  # Root path
  root to: proc { [ 200, {}, [ "Task Management API - v1.0.0" ] ] }
end
