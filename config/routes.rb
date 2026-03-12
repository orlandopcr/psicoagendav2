Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Devise
  devise_for :users,
    controllers: {
      registrations: "users/registrations",
      sessions: "users/sessions",
      omniauth_callbacks: "users/omniauth_callbacks"
    }

  # Root
  root "pages#home"
  get "pending_approval", to: "pages#pending_approval", as: :pending_approval

  # Dashboards
  get "dashboard/professional", to: "dashboard#professional", as: :professional_dashboard
  get "dashboard/patient", to: "dashboard#patient", as: :patient_dashboard

  # Profile
  resource :profile, only: [:show, :update]

  # Google Calendar
  get "google_calendar/connect", to: "google_calendar#connect", as: :connect_google_calendar
  delete "google_calendar/disconnect", to: "google_calendar#disconnect", as: :disconnect_google_calendar

  # Services
  resources :services, except: [:show]

  # Availabilities
  resources :availabilities, only: [:index, :create, :update, :destroy]

  # Appointments
  resources :appointments, only: [:index, :show, :new, :create] do
    member do
      patch :confirm
      patch :reject
      patch :cancel
      patch :complete
    end
    collection do
      get :available_slots
      get :professional_services
    end
  end

  # Notifications
  resources :notifications, only: [:index] do
    member do
      patch :mark_as_read
    end
    collection do
      patch :mark_all_as_read
    end
  end

  # Public booking
  get "booking/professionals", to: "booking#professionals", as: :booking_professionals
  get "booking/professionals/:id", to: "booking#show_professional", as: :booking_professional
  get "booking/professionals/:id/book", to: "booking#new_guest_booking", as: :new_guest_booking
  post "booking/professionals/:id/book", to: "booking#create_guest_booking", as: :guest_booking

  # Admin panel
  namespace :admin do
    get "/", to: "dashboard#index", as: :dashboard
    resources :users, only: [:index, :show, :edit, :update, :destroy] do
      member do
        patch :toggle_active
        patch :approve
        patch :reject
      end
    end
    resources :organizations
    resources :appointments, only: [:index]
    post "test_email", to: "base#test_email"
  end
end
