# typed: false

# Datos de los tutoriales para el controlador Stimulus "tour", tomados de I18n
# (config/locales/tutorial.<idioma>.yml). El JavaScript no tiene textos propios.
#
# Siempre va el recorrido general; además, el de la pantalla, si la vista lo declara con
# content_for :page_tour (p. ej. "lesson"). Ese se abre con el botón «?» de la barra superior.
module TutorialHelper
  GENERAL_TOUR = "general"
  # Recorridos que arrancan solos la primera vez que se visita su pantalla.
  AUTOSTART_PAGE_TOURS = %w[lesson].freeze

  def tutorial_config
    {
      tours: tutorial_tour_keys.index_with { |key| tutorial_tour(key) },
      labels: t("tutorial.controls")
    }
  end

  # El recorrido de esta pantalla ("lesson", "review"…), o nil.
  def page_tour
    key = content_for(:page_tour).presence
    key if key && I18n.exists?("tutorial.tours.#{key}")
  end

  # Qué recorrido arranca solo (la primera vez; el navegador recuerda que ya se vio): el general
  # en el inicio y algunos de pantalla (la guía de la lección). Vacío si ninguno.
  def tutorial_autostart
    return GENERAL_TOUR if current_page?(root_path)

    page_tour.presence_in(AUTOSTART_PAGE_TOURS).to_s
  end

  private

  def tutorial_tour_keys
    [ GENERAL_TOUR, page_tour ].compact.uniq
  end

  def tutorial_tour(key)
    tour = t("tutorial.tours.#{key}")
    { name: tour[:name], steps: Array(tour[:steps]).map { |step| step.slice(:key, :target, :open, :title, :body) } }
  end
end
