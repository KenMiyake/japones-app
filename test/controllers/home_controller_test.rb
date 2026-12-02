# typed: false

require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "la raíz saluda con おかえり y Bienvenido" do
    get root_path

    assert_response :success
    assert_select "h1", /おかえり/
    assert_select "svg.okaeri text.okaeri-char", 4
    assert_select "p", "Bienvenido"
  end

  test "durante el plan muestra el día de la semana actual y lleva a ella" do
    travel_to Date.new(2026, 12, 9) do
      get root_path
    end

    assert_select "p", /Semana\s+S4/
    assert_select "p", /día 3 de 7 · L/
    assert_select "a[href=?]", plan_week_path(plan_weeks(:s4)), "Continuar con S4"
    assert_select "ol li", 7
    assert_select "ol li:nth-child(3)[aria-current=date] .hanko", "今日"
  end

  test "una semana larga muestra todos sus días, en filas de siete" do
    travel_to Date.new(2026, 12, 1) do # S1 dura del 16-11 al 06-12: la siguiente es S4
      get root_path
    end

    assert_select "p", /día 16 de 21 · L/
    assert_select "ol.grid-cols-7 li", 21
    assert_select "ol li:nth-child(16)[aria-current=date] .hanko", "今日"
  end

  test "antes del plan indica cuándo empieza" do
    travel_to Date.new(2026, 11, 1) do
      get root_path
    end

    assert_select "p", /El plan empieza el 16 de noviembre de 2026/
  end

  test "muestra el repaso de hoy y lleva a él" do
    Srs::Card.create!(reviewable: lessons(:l01), card_type: "read", new_rank: 1)

    get root_path

    assert_select "a#home_review[href=?]", review_path, /1 tarjeta para hoy/
  end

  test "en el inicio solo Inicio aparece activo en el sidebar" do
    get root_path

    assert_select "aside#sidebar nav a[aria-current]", count: 1
    assert_select "aside#sidebar nav a[aria-current=page][href=?]", root_path
  end
end
