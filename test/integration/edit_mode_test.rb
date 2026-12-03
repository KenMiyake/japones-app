# typed: false

require "test_helper"

# Modo edición (D4, LayoutHelper#editing?): lo marcado con data-edit-only solo se ve con
# <body data-editing>, que el servidor pone según la cookie edit_mode del interruptor «Editar».
class EditModeTest < ActionDispatch::IntegrationTest
  CSS = Rails.root.join("app/assets/tailwind/application.css").read
  # Acciones de crear, editar o borrar: enlaces a /new o /edit y formularios con DELETE.
  EDIT_ACTIONS = "a[href*='/new'], a[href$='/edit'], form:has(input[name=_method][value=delete])"

  test "sin la cookie, el modo edición está apagado y el interruptor lo anuncia" do
    get plan_weeks_path

    assert_select "body:not([data-editing])"
    assert_select "header #edit_toggle[class~='lg:flex'][class~='hidden'] button[data-controller=edit-mode][aria-pressed=false]", "Editar"
  end

  test "con la cookie, el servidor renderiza la página ya en modo edición y el texto cambia" do
    cookies[:edit_mode] = "1"
    get plan_weeks_path

    assert_select "body[data-editing]"
    assert_select "#edit_toggle button[aria-pressed=true]", "Editando"
  end

  test "el CSS oculta lo de editar fuera del modo y el interruptor donde no hay nada que editar" do
    assert_match(/body:not\(\[data-editing\]\) \[data-edit-only\] \{\s*display: none;/, CSS)
    assert_match(/body:not\(:has\(\[data-edit-only\]\)\) #edit_toggle \{\s*display: none;/, CSS)
  end

  test "plan: desplazar el plan va marcado y sigue oculto en el móvil" do
    get plan_weeks_path

    assert_select "details#plan_shift[data-edit-only][class~='max-lg:hidden']"
    assert_all_edit_actions_marked
  end

  # Las secciones de la semana las aportan otros packs (kanji_study) y las marcan ellos.
  test "semana: lo propio de core no tiene acciones de edición sin marcar" do
    sections = PlanWeekSections.all
    PlanWeekSections.clear
    get plan_week_path(plan_weeks(:s1))

    assert_response :success
    assert_all_edit_actions_marked
  ensure
    sections&.each { |s| PlanWeekSections.register(s.key, partial: s.partial, position: s.position) }
  end

  test "inicio y repaso no tienen nada que editar" do
    [ root_path, review_path ].each do |path|
      get path

      assert_select EDIT_ACTIONS, count: 0
      assert_select "[data-edit-only]", count: 0
    end
  end

  private

  def assert_all_edit_actions_marked
    css_select(EDIT_ACTIONS).each do |node|
      assert node.ancestors.any? { |a| a.respond_to?(:[]) && a["data-edit-only"] } || node["data-edit-only"],
             "Sin data-edit-only: #{node.to_html.first(120)}"
    end
  end
end
