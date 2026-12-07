# typed: false

module NavigationHelper
  # Furigana de las palabras del menú (sidebar, barra inferior y barra superior). Se muestra
  # u oculta con el interruptor del menú 私 (cookie menu_furigana; activado por defecto).
  # Cada palabra: su lectura, o una lista de [texto, lectura] si mezcla kana (今日の課).
  MENU_READINGS = {
    "家" => "いえ", "復習" => "ふくしゅう", "計画" => "けいかく", "漢字" => "かんじ", "課" => "か",
    "言葉" => "ことば", "部品" => "ぶひん", "区別" => "くべつ", "全" => "ぜん", "他" => "ほか",
    "私" => "わたし", "今日の課" => [ [ "今日", "きょう" ], [ "の", nil ], [ "課", "か" ] ]
  }.freeze

  def menu_furigana?
    cookies[:menu_furigana] != "0"
  end

  # 復習 → <ruby class="menu-ruby">復習<rp>(</rp><rt>ふくしゅう</rt><rp>)</rp></ruby>
  def menu_kanji(text)
    reading = MENU_READINGS[text]
    return text unless reading

    segments = reading.is_a?(String) ? [ [ text, reading ] ] : reading
    tag.ruby(class: "menu-ruby") do
      safe_join(segments.map do |base, rt|
        rt ? safe_join([ base, tag.rp("("), tag.rt(rt), tag.rp(")") ]) : base
      end)
    end
  end

  # La lección que toca (Minna::CurrentLesson), una sola vez por petición: la usan la barra
  # superior y el Inicio.
  def current_lesson_progress
    return @current_lesson_progress if defined?(@current_lesson_progress)

    @current_lesson_progress = Minna::CurrentLesson.call
  end

  # key: identificador para el tutorial (data-tour="…"). Ver config/locales/tutorial.es.yml.
  # desktop_only: la sección es de edición y no se ofrece en el móvil (ADR 0008).
  # exact: activo solo en su página, no en las de debajo (p. ej. «Todas las lecciones»).
  NavItem = Data.define(:kanji, :label, :path, :key, :desktop_only, :exact) do
    def initialize(kanji:, label:, path:, key: nil, desktop_only: false, exact: false) = super
  end

  # Menú desplegable del sidebar. path: su índice, al que enlaza el icono con el menú
  # colapsado. key: identifica el grupo (cookie del estado abierto y data-tour).
  NavGroup = Data.define(:kanji, :label, :path, :key, :items)

  # El sidebar: secciones sueltas arriba y luego los menús desplegables.
  # Para añadir una sección, agrégala a la lista que corresponda.
  def nav_entries
    [
      NavItem.new("家", "Inicio", root_path, :home, false, true),
      NavItem.new("復習", "Repaso", review_path, :review),
      NavItem.new("計画", "Plan", plan_weeks_path, :plan),
      NavGroup.new("漢字", "Kanji", kanjis_path, :kanji_menu, kanji_nav_items),
      NavGroup.new("課", "Lecciones", lessons_path, :lessons, lesson_nav_items)
    ]
  end

  # Sabidos, Pendientes y Difíciles son filtros de la lista de kanji (/kanjis?status=…).
  def kanji_nav_items
    [
      NavItem.new("漢字", "Kanji", kanjis_path, :kanji),
      NavItem.new("言葉", "Palabras", words_path, :words),
      NavItem.new("部品", "Piezas", components_path, :components),
      NavItem.new("区別", "Distinguir", confusable_groups_path, :distinguish)
    ]
  end

  # Las lecciones con contenido (una consulta por petición) y el índice de todas.
  def lesson_nav_items
    @lesson_nav_items ||= Minna::LessonSection.lessons_with_content.map do |lesson|
      NavItem.new(lesson.code, lesson.title.presence || "Sin título", lesson_path(lesson))
    end + [ NavItem.new("全", "Todas las lecciones", lessons_path, nil, false, true) ]
  end

  # Todas las secciones del sidebar, sin los grupos.
  def nav_items
    nav_entries.flat_map { |entry| entry.is_a?(NavGroup) ? entry.items : [ entry ] }
  end

  # También bajo su índice aunque la página no esté en la lista (p. ej. una lección sin contenido).
  def nav_group_active?(group)
    request.path.start_with?("#{group.path}/") || group.items.any? { |item| nav_item_active?(item) }
  end

  # Abierto si contiene la página actual o si se dejó abierto (cookie del controlador sidebar).
  def nav_group_open?(group)
    nav_group_active?(group) || cookies["nav_group_#{group.key}"] == "1"
  end

  # Destinos de la barra inferior del móvil (ADR 0008). El resto de secciones va en «Más»,
  # que abre el cajón lateral.
  def bottom_nav_items
    [
      NavItem.new("家", "Inicio", root_path, :home),
      NavItem.new("復習", "Repaso", review_path, :review),
      NavItem.new("計画", "Plan", plan_weeks_path, :plan)
    ]
  end

  # «Más» está activo cuando la página es de una sección que no tiene botón propio abajo.
  def more_nav_active?
    bottom_paths = bottom_nav_items.map(&:path)
    nav_items.any? { |item| bottom_paths.exclude?(item.path) && nav_item_active?(item) }
  end

  # Tarjetas para hoy (vencidas + nuevas), para el contador de «Repaso».
  # Coste: 4 consultas (2 COUNT y 2 pluck de Srs::ReviewQueue#counts) en cada página que
  # muestra la barra, también en el escritorio, porque la barra se oculta con CSS.
  # Se calcula una vez por petición (@review_counts vive en la vista) y reutiliza el del
  # inicio, que lo calcula su controlador. En modo enfocado no se llama.
  def review_pending_count
    @review_counts ||= Srs::ReviewQueue.new.counts
    @review_counts.values.sum
  end

  # Modo enfocado (móvil): sin cabecera ni barra inferior, solo una salida arriba.
  # Lo activa la vista con <% content_for :focus_mode, "1" %> (p. ej. el repaso).
  def focus_mode?
    content_for?(:focus_mode)
  end

  # Opciones del menú de usuario. Todas "pronto" hasta que exista la autenticación.
  def user_menu_items
    [
      NavItem.new("人", "Perfil", nil),
      NavItem.new("設", "Preferencias", nil),
      :divider,
      NavItem.new("出", "Cerrar sesión", nil)
    ]
  end

  # Ruta de navegación de la barra superior:
  #   <% content_for :breadcrumbs, breadcrumbs([ "Plan de estudio", plan_weeks_path ], [ "S5" ]) %>
  # Cada elemento es [texto, path]; el último (sin path) es la página actual.
  def breadcrumbs(*items)
    safe_join(items.each_with_index.map do |(label, path), index|
      separator = index.zero? ? "".html_safe : tag.li("/", class: "text-sumi/25", "aria-hidden": "true")
      crumb = if path
        tag.li(link_to(label, path, class: "transition-colors hover:text-sumi"))
      else
        tag.li(label, class: "truncate font-medium text-sumi", "aria-current": "page")
      end
      separator + crumb
    end)
  end

  def sidebar_collapsed?
    cookies[:sidebar_collapsed] == "1"
  end

  def nav_item_active?(item)
    return false if item.path.nil?

    current_page?(item.path) || (!item.exact && request.path.start_with?("#{item.path}/"))
  end
end
