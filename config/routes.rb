Rails.application.routes.draw do
  devise_for :users

  root "pages#home"
  get "up" => "rails/health#show", as: :rails_health_check
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest # lets people install the site on their phone

  # Invite link: /join/<token> adds the logged-in user to the group
  get "join/:token", to: "invitations#show", as: :join

  resources :groups, only: %i[index show new create] do
    resources :events, only: %i[new create]
    resource :invite_link, only: :update             # organiser: make a new link, the old one stops working
  end

  resources :events, only: :show do
    resource :availability, only: %i[show update]   # step 2: calendar + budget
    resource :ideas, only: :show do                 # step 3: AI planning assistant
      post :generate
    end
    resources :activities, only: :create             # add your own idea
    resources :ai_messages, only: :create            # chat with the assistant
    resource :poll, only: %i[show create] do         # step 4: vote
      post :close
    end
    resources :poll_votes, only: :create
    resource :plan, only: %i[show update]            # "It's a plan." + open it to new people
    resource :attendance, only: %i[create destroy]   # join a plan / can't make it
    resource :chat, only: :show                      # group chat
    resources :group_messages, only: :create
  end
end
