Rails.application.routes.draw do
  get "pages/home"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "pages#home"


  # --- In-app documentation: /help picks a guide by role; /help/user and /help/admin are explicit ---
  get "help",        to: "help#index", as: :help
  get "help/:guide", to: "help#show",  as: :help_guide, constraints: { guide: /user|admin/ }

  # --- Authentication (Google OAuth via OmniAuth) ---
  get    "login",                       to: "sessions#new",       as: :login        # US-4
  get    "admin/login",                 to: "sessions#admin_new", as: :admin_login  # US-23
  get    "auth/google_oauth2/callback", to: "sessions#create"
  get    "auth/failure",                to: "sessions#failure"
  delete "logout",                      to: "sessions#destroy",   as: :logout

  # --- Member area: always scoped to the signed-in member (no :id in URL) ---
  resource :dashboard, only: :show

  # --- Events: list for signed-in members (US-1, US-2) and single-event page (US-20) ---
  resources :events, only: [ :index, :show ] do
    resources :attendances, only: [ :create, :destroy ], shallow: true
  end

  # --- Admin area: every controller inherits Admin::BaseController ---
  namespace :admin do
    resource :dashboard, only: :show
    resource :event_summary, only: :show # US-15 (US-14 adds the classification chart)
    resource :year_end_report, only: :show # US-21 (HTML page + .csv export)
    resources :roster, only: [ :index, :show ] # US-26 roster; US-13 adds per-member attendance
    resources :events, except: :show
    resources :members, only: [ :new, :create, :edit, :update, :destroy ]
    resources :privileges, only: :index do
      member do
        patch :grant
        patch :revoke
        patch :transfer
      end
    end
  end
  namespace :api do
    post "attendance", to: "attendance#create"
  end
end
