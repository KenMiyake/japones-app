# typed: false

require "test_helper"

class TopbarTest < ActionDispatch::IntegrationTest
  test "muestra la ruta de navegación de la página" do
    get plan_week_path(plan_weeks(:s4))

    assert_select "header nav[aria-label=Ruta]" do
      assert_select "a[href=?]", plan_weeks_path, "Plan de estudio"
      assert_select "li[aria-current=page]", "S4"
    end
  end

  test "el atajo lleva a la lección que toca (今課), no a la semana" do
    travel_to Date.new(2026, 12, 9) do # S4: L08–L09
      get root_path
    end

    assert_select "header a#current_lesson[href=?]", lesson_path(lessons(:l08)), /L08/
    assert_select "header a#current_lesson .menu-ruby .menu-ruby-rt", %w[きょう か].size
  end

  test "con todo el libro hecho no hay atajo" do
    Lesson.update_all(completed_at: Time.current)

    get root_path

    assert_select "header a#current_lesson", count: 0
  end

  test "el menú de usuario está cerrado y sus opciones aún no están disponibles" do
    get root_path

    assert_select "[data-controller=dropdown]:not([data-open])"
    assert_select "button[aria-haspopup=menu][aria-expanded=false]"
    assert_select "#user-menu [role=menuitem][aria-disabled=true]", 3
    assert_select "#user-menu", /Cerrar sesión/
  end
end
