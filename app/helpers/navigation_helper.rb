# typed: false

module NavigationHelper
  # Furigana de las palabras del menú (sidebar, barra inferior y barra superior). Se muestra
  # u oculta según el ajuste del menú 私 (cookie menu_furigana): al pasar el ratón (por
  # defecto), siempre o nunca.
  # Cada kanji lleva su propia lectura, centrada sobre él (復 ふく, 習 しゅう); 今日 se lee
  # entero (きょう). nil: sin lectura (el の de 今日の課).
  MENU_READINGS = {
    "家" => [ %w[家 いえ] ], "復習" => [ %w[復 ふく], %w[習 しゅう] ], "計画" => [ %w[計 けい], %w[画 かく] ],
    "漢字" => [ %w[漢 かん], %w[字 じ] ], "課" => [ %w[課 か] ], "言葉" => [ %w[言 こと], %w[葉 ば] ],
    "部品" => [ %w[部 ぶ], %w[品 ひん] ], "区別" => [ %w[区 く], %w[別 べつ] ], "全" => [ %w[全 ぜん] ],
    "他" => [ %w[他 ほか] ], "私" => [ %w[私 わたし] ],
    "今日の課" => [ %w[今日 きょう], [ "の", nil ], %w[課 か] ]
  }.freeze

  MENU_FURIGANA_MODES = { "hover" => "Al pasar el ratón", "always" => "Siempre", "never" => "Nunca" }.freeze

  # Valores antiguos de la cookie: "1" (sí) y "0" (no).
  def menu_furigana_mode
    value = { "1" => "always", "0" => "never" }.fetch(cookies[:menu_furigana].to_s, cookies[:menu_furigana].to_s)
    MENU_FURIGANA_MODES.key?(value) ? value : "hover"
  end

  # 復習 → <span class="menu-ruby"><span class="menu-ruby-base">復<span class="menu-ruby-rt">ふく</span></span>…
  # La lectura va en posición absoluta sobre su kanji (CSS): no ocupa sitio, así que el menú
  # no se mueve al encenderla o apagarla. Se oculta a los lectores de pantalla: al lado ya
  # está el nombre de la sección.
  # rt_class: clases extra para la lectura (p. ej. un fondo si cruza un borde, como en 私).
  def menu_kanji(text, rt_class: nil)
    segments = MENU_READINGS[text]
    return text unless segments

    tag.span(class: "menu-ruby") do
      safe_join(segments.map do |base, reading|
        next base unless reading

        tag.span(class: "menu-ruby-base") { safe_join([ base, tag.span(reading, class: [ "menu-ruby-rt", rt_class ], "aria-hidden": "true") ]) }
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
