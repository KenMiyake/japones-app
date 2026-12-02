# typed: false

# Rutas del pack srs.
scope module: :srs do
  # La cola de hoy: GET /review
  resource :review, only: :show

  # Responder una tarjeta: POST /review/answers (card_id, rating, return_to)
  resources :review_answers, only: :create, path: "review/answers"

  # Deshacer el último repaso: POST /review/undo (o uno ofrecido: review firmado, return_to)
  resource :review_undo, only: :create, path: "review/undo"
end
