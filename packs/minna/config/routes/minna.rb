# typed: false

# Rutas del pack minna.
scope module: :minna do
  # Lecciones: /lessons y /lessons/L07
  resources :lessons, only: %i[index show] do
    # Darla por hecha a mano: POST / DELETE /lessons/L05/completion
    resource :completion, only: %i[create destroy], controller: "lesson_completions"
  end

  # Marcar / desmarcar una casilla del checklist: PATCH /checklist_items/:id
  resources :checklist_items, only: :update

  # Cambiar el estado de un punto del mapa de la lección: PATCH /map_points/:id (status)
  resources :map_points, only: :update

  # Completar una entrada de vocabulario (lectura, significado, nota)
  resources :vocabulary_entries, only: %i[edit update]
end
