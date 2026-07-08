Rails.application.routes.draw do
  get "home/index"
  devise_for :users

  # YouTube search
  get "youtube/search", to: "youtube#search", as: :youtube_search

  # Submissions
  resources :submissions, only: [ :create, :destroy ]

  # Leagues and Rounds
  resources :leagues do
    member do
      post :join
      delete :leave
      get :chat
      get :members
    end
    resources :rounds, only: [ :show, :new, :create ]
    resources :messages, only: [ :create ]
    resources :memberships, only: [ :update, :destroy ]
  end
  resources :rounds, only: [ :show ] do
    member do
      get :search
      post :create_playlist
    end
    resources :votes, only: [ :create ] do
      collection do
        post :submit
      end
    end
    resources :messages, only: [ :create ]
  end

  # Site admin
  namespace :admin do
    resources :users, only: [ :index ] do
      post :impersonate, on: :member
    end
    delete "impersonation", to: "users#stop_impersonating", as: :stop_impersonating
  end

  # Join via invite code
  get "join/:invite_code", to: "leagues#join_via_code", as: :join_via_code
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  root "home#index"
end
