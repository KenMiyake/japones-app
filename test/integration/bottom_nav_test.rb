# typed: false

require "test_helper"

# Barra de navegación inferior del móvil y modo enfocado del repaso (ADR 0008).
class BottomNavTest < ActionDispatch::IntegrationTest
  test "tiene Inicio, Repaso, Plan y Más, solo por debajo de lg" do
    get plan_weeks_path

    assert_select "nav#bottom_nav[class~='lg:hidden']" do
      assert_select "a[href=?]", root_path, /Inicio/
      assert_select "a[href=?]", review_path, /Repaso/
      assert_select "a[href=?]", plan_weeks_path, /Plan/
      assert_select "button[data-action='sidebar#open']", /Más/
    end
  end

  test "marca el destino actual" do
    get plan_week_path(plan_weeks(:s1))

    assert_select "nav#bottom_nav a[aria-current=page]", count: 1
    assert_select "nav#bottom_nav a[aria-current=page][href=?]", plan_weeks_path
  end

  test "en el inicio solo Inicio está activo" do
    get root_path

    assert_select "nav#bottom_nav a[aria-current=page][href=?]", root_path
    assert_select "nav#bottom_nav a[aria-current=page]", count: 1
  end

  test "Más se marca activo en las secciones que no tienen botón propio" do
    get kanjis_path
    assert_select "nav#bottom_nav a[aria-current=page]", count: 0
    assert_select "nav#bottom_nav button.text-sumi", /Más/

    get plan_weeks_path
    assert_select "nav#bottom_nav button.text-nezumi", /Más/
  end

  test "Repaso muestra las tarjetas pendientes de hoy" do
    Srs::Card.create!(reviewable: lessons(:l01), card_type: "read", new_rank: 1)
    Srs::Card.create!(reviewable: lessons(:l01), card_type: "write", new_rank: 2)

    get kanjis_path

    assert_select "nav#bottom_nav a[href=?]", review_path do
      assert_select "[data-review-count]", "2"
      assert_select ".sr-only", /2 tarjetas para hoy/
    end
  end

  test "sin tarjetas pendientes no hay contador" do
    get kanjis_path

    assert_select "nav#bottom_nav [data-review-count]", count: 0
  end

  test "Más abre el cajón y anuncia su estado" do
    get root_path

    assert_select "nav#bottom_nav button[data-sidebar-target=opener][aria-controls=sidebar][aria-expanded=false]", /Más/
    assert_select "aside#sidebar button[data-sidebar-target=closeButton][aria-label]"
  end

  test "Pendientes no se ofrece en el móvil: ni en el cajón ni como filtro de la lista" do
    get root_path
    assert_select "aside#sidebar a[href=?]", pending_kanjis_path, count: 0

    get kanjis_path
    assert_select "nav[aria-label='Filtrar por estado'] a[class~='max-lg:hidden']", count: 1 do |links|
      assert_equal kanjis_path(status: "pending"), links.first["href"]
    end
  end

  test "la cabecera del móvil ya no tiene botón de menú" do
    get root_path

    assert_select "header button[data-action='sidebar#open']", count: 0
  end

  test "el repaso va en modo enfocado: sin barra inferior, cabecera oculta en el móvil y salida al inicio" do
    get review_path

    assert_select "nav#bottom_nav", count: 0
    assert_select "header[class~='max-lg:hidden']"
    assert_select "[class~='sticky'] a#focus_exit[href=?][aria-label]", root_path
  end

  test "fuera del repaso no hay modo enfocado" do
    get root_path

    assert_select "a#focus_exit", count: 0
    assert_select "header[class~='max-lg:hidden']", count: 0
  end
end
