# typed: false

# Datos de los tutoriales para el controlador Stimulus "tour", tomados de I18n
# (config/locales/tutorial.<idioma>.yml). El JavaScript no tiene textos propios.
#
# Siempre va el recorrido general; además, el de la pantalla, si la vista lo declara con
# content_for :page_tour (p. ej. "lesson"). Ese se abre con el botón «?» de la barra superior.
#
# Un paso puede cambiar según el estado de la pantalla: la vista declara sus estados con
# content_for :tour_variants ("no_cards finished"…) y el paso toma la primera de sus `variants`
# que esté activa.
module TutorialHelper
  GENERAL_TOUR = "general"
  # Recorridos que arrancan solos la primera vez que se visita su pantalla.
  AUTOSTART_PAGE_TOURS = %w[lesson].freeze
  STEP_KEYS = %i[key target open title body action action_label].freeze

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
    return GENERAL_TOUR if home_page?

    page_tour.presence_in(AUTOSTART_PAGE_TOURS).to_s
  end

  # El general arranca aunque ya se haya visto: se pidió desde 私 en otra pantalla
  # (tutorial_general_path), que lleva al inicio con ?tour=general.
  def tutorial_forced?
    home_page? && params[:tour] == GENERAL_TOUR
  end

  # Dónde se abre el recorrido general: en el inicio, ahí mismo; desde otra pantalla, en el inicio,
  # porque sus pasos señalan el inicio.
  def tutorial_general_path
    root_path(tour: GENERAL_TOUR)
  end

  def home_page?
    current_page?(root_path)
  end

  private

  def tutorial_tour_keys
    [ GENERAL_TOUR, page_tour ].compact.uniq
  end

  def tutorial_tour(key)
    tour = t("tutorial.tours.#{key}")
    { name: tour[:name], steps: Array(tour[:steps]).map { |step| tutorial_step(step) } }
  end

  def tutorial_step(step)
    variant = Hash(step[:variants]).find { |name, _| tutorial_variants.include?(name.to_s) }&.last
    step.merge(Hash(variant)).slice(*STEP_KEYS)
  end

  def tutorial_variants
    @tutorial_variants ||= content_for(:tour_variants).to_s.split
  end
end
