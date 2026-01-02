Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Dashboard
  root to: "dashboard#show"

  # Search
  get "search", to: "search#show"

  # PAI Explorer routes
  get "history/*path", to: "explorer#show", defaults: { root: "history" }, as: :history_path, format: false
  get "history", to: "explorer#show", defaults: { root: "history", path: "" }, as: :history_root

  get "skills/*path", to: "explorer#show", defaults: { root: "skills" }, as: :skills_path, format: false
  get "skills", to: "explorer#show", defaults: { root: "skills", path: "" }, as: :skills_root

  get "knowledge/*path", to: "explorer#show", defaults: { root: "knowledge" }, as: :knowledge_path, format: false
  get "knowledge", to: "explorer#show", defaults: { root: "knowledge", path: "" }, as: :knowledge_root

  get "prompts/*path", to: "explorer#show", defaults: { root: "prompts" }, as: :prompts_path, format: false
  get "prompts", to: "explorer#show", defaults: { root: "prompts", path: "" }, as: :prompts_root

  get "agents/*path", to: "explorer#show", defaults: { root: "agents" }, as: :agents_path, format: false
  get "agents", to: "explorer#show", defaults: { root: "agents", path: "" }, as: :agents_root
end
