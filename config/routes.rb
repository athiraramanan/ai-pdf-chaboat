Rails.application.routes.draw do
  root "documents#new"

  resources :documents, only: [:new, :create]
  get "chats", to: "chats#index"
  post "chats/ask", to: "chats#ask"

  post "pricing/calculate", to: "pricing#calculate"
end
