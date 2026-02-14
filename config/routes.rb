Rails.application.routes.draw do
  root "documents#new"

  resources :documents, only: [:new, :create]
  resources :chats, only: [:index]
  post "chats/ask", to: "chats#ask"
end
