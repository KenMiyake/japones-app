# typed: false

require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  GUIDE = Rails.root.join("packs/minna/test/fixtures/files/guide")

  test "la raíz saluda con おかえり en una línea" do
    get root_path

    assert_response :success
    assert_select "h1", /おかえり/
  end

  test "muestra el repaso de hoy como acción principal y lleva a él" do
    Srs::Card.create!(reviewable: lessons(:l01), card_type: "read", new_rank: 1)

    get root_path

    assert_select "a#home_review.bg-sumi[href=?]", review_path, /1 tarjeta para hoy/
  end

  test "muestra la lección que toca según el calendario y sus accesos" do
    Minna::Importer.call(source_dir: GUIDE) # L08 con contenido

    travel_to Date.new(2026, 12, 9) do # S4: L08–L09
      get root_path
    end

    assert_select "#home_lesson h2", /L08/
    assert_select "#home_lesson a[href=?]", lesson_path(lessons(:l08)), /Ver lección/
    assert_select "#home_lesson_shortcuts a[href=?]", lesson_path(lessons(:l08), tab: "vocabulary", anchor: "vocabulary"), /Vocabulario/
    assert_select "#home_lesson_shortcuts a", /Checklist\s+1 \/ 3/
  end

  test "si la lección que toca está hecha, pasa a la siguiente" do
    lessons(:l08).update!(completed_at: Time.current)

    travel_to Date.new(2026, 12, 9) do
      get root_path
    end

    assert_select "#home_lesson h2", /L09/
    assert_select "#home_lesson", /todavía no tiene guía/
  end

  test "muestra el avance del libro: hechas sobre el total y cuántas tienen guía" do
    Minna::Importer.call(source_dir: GUIDE)
    lessons(:l01).update!(completed_at: Time.current)

    get root_path

    assert_select "#home_book h2", /Minna no Nihongo I\s+· llevas un 4 %/ # 1 de 25
    assert_select "#home_book ol li", Lesson.where(number: 1..25).count
    assert_select "#home_book", /1 de 25 hechas · 1 de 25 con guía/
  end

  test "con el libro terminado lo dice" do
    Lesson.update_all(completed_at: Time.current)

    get root_path

    assert_select "#home_lesson h2", /Terminaste Minna no Nihongo I/
  end

  test "en el inicio solo Inicio aparece activo en el sidebar" do
    get root_path

    assert_select "aside#sidebar nav a[aria-current]", count: 1
    assert_select "aside#sidebar nav a[aria-current=page][href=?]", root_path
  end
end
