# typed: false

# Rutas del pack core (lecciones y semanas del plan).
resources :plan_weeks, only: %i[index show]
# Desplazar el plan desde una semana (POST /plan_shift)
resource :plan_shift, only: :create
