# typed: false

module NavigationHelper
  # key: identificador para el tutorial (data-tour="…"). Ver config/locales/tutorial.es.yml.
  # desktop_only: la sección es de edición y no se ofrece en el móvil (ADR 0008).
  NavItem = Data.define(:kanji, :label, :path, :key, :desktop_only) do
    def initialize(kanji:, label:, path:, key: nil, desktop_only: false) = super
  end

  # Secciones del sidebar. path: nil = todavía no implementada (se muestra como "pronto").
  def nav_items
    [
      NavItem.new("計画", "Plan", plan_weeks_path, :plan),
      NavItem.new("復習", "Repaso", review_path, :review),
      NavItem.new("課", "Lecciones", lessons_path, :lessons),
      NavItem.new("未完", "Pendientes", pending_kanjis_path, :pending, true),
      NavItem.new("漢字", "Kanji", kanjis_path, :kanji),
      NavItem.new("言葉", "Palabras", words_path, :words),
      NavItem.new("部品", "Piezas", components_path, :components),
      NavItem.new("区別", "Distinguir", confusable_groups_path, :distinguish),
      NavItem.new("既知", "Sabidos", known_kanjis_path, :known)
    ]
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

    current_page?(item.path) || request.path.start_with?("#{item.path}/")
  end
end
