# typed: false

require "test_helper"

# Modo edición (D4, LayoutHelper#editing?): lo marcado con data-edit-only solo se ve con
# <body data-editing>, que el servidor pone según la cookie del interruptor «Editar».
class EditModeTest < ActionDispatch::IntegrationTest
  CSS = Rails.root.join("app/assets/tailwind/application.css").read

  test "sin la cookie, el modo edición está apagado y el interruptor lo anuncia" do
    get plan_weeks_path

    assert_select "body:not([data-editing])"
    assert_select "header #edit_toggle[class~='lg:flex'][class~='hidden'] button[data-controller=edit-mode][aria-pressed=false]", "Editar"
  end

  test "con la cookie, el servidor renderiza la página ya en modo edición" do
    cookies[:editing] = "1"
    get plan_weeks_path

    assert_select "body[data-editing]"
    assert_select "#edit_toggle button[aria-pressed=true]"
  end

  test "lo de editar del plan va marcado y sigue oculto en el móvil" do
    get plan_weeks_path

    assert_select "details#plan_shift[data-edit-only][class~='max-lg:hidden']"
  end

  test "el CSS oculta lo de editar fuera del modo y el interruptor donde no hay nada que editar" do
    assert_match(/body:not\(\[data-editing\]\) \[data-edit-only\] \{\s*display: none;/, CSS)
    assert_match(/body:not\(:has\(\[data-edit-only\]\)\) #edit_toggle \{\s*display: none;/, CSS)
  end

  test "el inicio no tiene nada que editar, así que no ofrece el interruptor" do
    get root_path

    assert_select "[data-edit-only]", count: 0
  end
end
