# typed: true

require "test_helper"

class TutorialTest < ActionDispatch::IntegrationTest
  GUIDE = Rails.root.join("packs/minna/test/fixtures/files/guide")

  # Elementos que solo existen en ciertos estados: sin ellos, el paso se muestra centrado.
  CONDITIONAL_TARGETS = {
    "lesson_undo" => "solo tras responder una tarjeta de la lección",
    "lesson_card" => "solo si queda una tarjeta pendiente",
    "lesson_study" => "solo si la lección tiene tarjetas",
    "lesson_tab_tarjetas" => "solo si la lección tiene tarjetas",
    "kanji_pager" => "solo si la lección tiene más de un kanji",
    "kanji_confusables" => "solo si el kanji está en un grupo",
    "kanji_cards" => "solo si el kanji tiene tarjetas de repaso",
    "kanjis_legend" => "solo si algún kanji tiene el punto ocre",
    "review_card" => "solo si queda una tarjeta",
    "edit_toggle" => "lo oculta el CSS si no hay nada editable; en modo foco no está"
  }.freeze

  def tour_config
    JSON.parse(css_select("body").first["data-tour-config-value"])
  end

  def assert_targets_exist(tour)
    tour_config.dig("tours", tour, "steps").flat_map { |step| [ step["target"], step["open"] ] }.compact.uniq.each do |target|
      next if CONDITIONAL_TARGETS.key?(target) && css_select("[data-tour='#{target}']").empty?

      assert_select "[data-tour=?]", target, { minimum: 1 }, "#{tour}: no existe data-tour=\"#{target}\""
    end
  end

  test "los textos de todos los recorridos vienen completos de I18n" do
    tours = I18n.t("tutorial.tours")

    assert_includes tours.keys, :general
    tours.each do |key, tour|
      assert tour[:name].present?, "recorrido #{key} sin nombre"
      assert_operator tour[:steps].size, :>=, 3, "recorrido #{key} con muy pocos pasos"
      tour[:steps].each do |step|
        assert step[:key].present?, "#{key}: paso sin key"
        assert step[:title].present?, "#{key}/#{step[:key]} sin título"
        assert step[:body].present?, "#{key}/#{step[:key]} sin texto"
      end
    end
    %i[next previous skip finish progress].each do |label|
      assert I18n.exists?("tutorial.controls.#{label}"), "falta tutorial.controls.#{label}"
    end
  end

  test "el layout entrega el recorrido general y, si la pantalla lo tiene, el suyo" do
    get root_path
    assert_equal %w[general], tour_config["tours"].keys
    assert_equal "Siguiente", tour_config["labels"]["next"]

    get review_path
    assert_equal %w[general review], tour_config["tours"].keys
  end

  def general_step(key)
    tour_config.dig("tours", "general", "steps").find { |step| step["key"] == key }
  end

  test "los pasos del recorrido general apuntan a elementos del inicio" do
    get root_path

    assert_targets_exist("general")
    %w[home_review home_lesson home_book].each do |target|
      assert_includes tour_config.dig("tours", "general", "steps").pluck("target"), target
    end
  end

  test "el recorrido general acaba en un botón que lleva a un elemento del inicio" do
    get root_path
    start = general_step("start")

    assert start["action"].present?, "el último paso no tiene acción"
    assert start["action_label"].present?, "el último paso no tiene el texto del botón"
    assert_select "[data-tour=?]", start["action"]
  end

  test "sin tarjetas para hoy, el recorrido lo dice y acaba en la lección de hoy" do
    Srs::Review.delete_all
    Srs::Card.delete_all
    get root_path

    assert_match(/Hoy estás al día/, general_step("review")["body"])
    start = general_step("start")
    if css_select("[data-tour=home_lesson_link]").any?
      assert_equal "home_lesson_link", start["action"]
      assert_match(/lección/, start["action_label"])
    else # sin lección que toque (libro terminado): sigue llevando al repaso
      assert_equal "home_review", start["action"]
    end
    assert_nil general_step("review")["variants"], "las variantes no deben llegar al navegador"
  end

  test "con tarjetas para hoy, el recorrido acaba en el primer repaso" do
    skip "los fixtures no tienen tarjetas para hoy" if Srs::ReviewQueue.new.counts.values.sum.zero?

    get root_path
    assert_no_match(/Hoy estás al día/, general_step("review")["body"])
    assert_equal "home_review", general_step("start")["action"]
  end

  test "pedido desde otra pantalla, el recorrido general lleva al inicio y arranca aunque ya se viera" do
    get plan_weeks_path
    assert_select "#user-menu a#tutorial_general_link[href=?]", root_path(tour: "general")

    get root_path(tour: "general")
    assert_select "body[data-tour-autostart-value=general][data-tour-force-value=true]"

    get root_path
    assert_select "body[data-tour-force-value]", count: 0
  end

  test "los pasos de cada guía de pantalla apuntan a elementos de esa pantalla" do
    Minna::Importer.call(source_dir: GUIDE)
    kanji = KanjiStudy::Kanji.where.not(plan_week_id: nil).first
    pages = {
      "lesson" => lesson_path(Lesson.find(Minna::LessonSection.first!.lesson_id)),
      "review" => review_path,
      "kanjis" => kanjis_path,
      "kanji" => kanji_path(kanji),
      "plan" => plan_weeks_path
    }

    pages.each do |tour, path|
      get path
      assert_includes tour_config["tours"].keys, tour, "#{path} no ofrece la guía #{tour}"
      assert_targets_exist(tour)
    end
  end

  test "el general arranca solo en el inicio y la guía de la lección en las lecciones" do
    get root_path
    assert_select "body[data-tour-autostart-value=general]"

    get plan_weeks_path
    assert_select "body[data-tour-autostart-value='']"

    Minna::Importer.call(source_dir: GUIDE)
    get lesson_path(Lesson.find(Minna::LessonSection.first!.lesson_id))
    assert_select "body[data-tour-autostart-value=lesson]"
  end

  test "las pantallas con guía tienen el botón «?» y el menú la ofrece" do
    get plan_weeks_path
    assert_select "#page_help[data-action~='tour#start'][data-tour-tour-param=plan]"
    assert_select "#user-menu a#tutorial_general_link", /Ver tutorial general/
    assert_select "#user-menu button[data-tour-tour-param=plan]", /Ayuda de esta pantalla/

    get review_path # modo foco: el «?» sigue disponible
    assert_select "#page_help[data-tour-tour-param=review]"

    get root_path
    assert_select "#page_help", count: 0
    assert_select "#user-menu button[data-tour-tour-param=general]", /Ver tutorial general/
  end
end
