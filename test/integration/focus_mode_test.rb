# typed: false

require "test_helper"

# Modo enfocado del repaso en el escritorio (D5): sin menú lateral; Esc o «←» lo devuelven.
class FocusModeTest < ActionDispatch::IntegrationTest
  test "el repaso oculta el menú lateral y ofrece Esc y «←» para devolverlo" do
    get review_path

    assert_select "body[data-focus][data-controller~=focus-mode]"
    assert_match "keydown.esc@window->focus-mode#exit", css_select("body").first["data-action"]
    assert_select "header button#focus_menu[data-action='focus-mode#exit'][aria-controls=sidebar][aria-label]"
    assert_match(/body\[data-focus\] #sidebar/, Rails.root.join("app/assets/tailwind/application.css").read)
  end

  test "la barra superior usa la columna del repaso y no muestra la semana ni el menú de usuario" do
    get review_path

    assert_select "header div[class~='max-w-2xl'] nav[aria-label=Ruta]"
    assert_select "header a[title='Semana actual']", count: 0
    assert_select "header [data-controller=dropdown]", count: 0
    assert_select "#edit_toggle", count: 0
  end

  test "el contenido ocupa el sitio del menú en el modo enfocado" do
    get review_path

    assert_select "body > div[class~='lg:group-data-focus/sidebar:pl-0!']"
  end

  test "fuera del repaso no hay modo enfocado" do
    get plan_weeks_path

    assert_select "body[data-focus]", count: 0
    assert_select "body[data-controller~=focus-mode]", count: 0
    assert_select "#focus_menu", count: 0
  end

  test "la tarjeta de una lección no hereda el modo enfocado ni el tamaño del repaso" do
    Minna::Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))
    KanjiStudy::CardSync.sync_all

    get lesson_path(lessons(:l08))

    assert_select "body[data-focus]", count: 0
    assert_select "section#tarjetas .review-card"
    assert_select "section#tarjetas .review-card[data-standalone]", count: 0
  end

  test "en el repaso la tarjeta es protagonista y hay una línea de progreso de la sesión" do
    Srs::Card.create!(reviewable: lessons(:l01), card_type: "read", new_rank: 1)
    Srs::Card.create!(reviewable: lessons(:l01), card_type: "write", new_rank: 2)

    get review_path

    assert_select ".review-card[data-standalone]"
    assert_select "#review_progress[role=progressbar][aria-valuenow='0'][aria-valuemax='2']"
  end
end
