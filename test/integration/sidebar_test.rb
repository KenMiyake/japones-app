# typed: false

require "test_helper"

class SidebarTest < ActionDispatch::IntegrationTest
  test "el sidebar marca la sección actual" do
    get plan_weeks_path

    assert_select "aside#sidebar nav a[aria-current=page]", /Plan/
  end

  test "la sección sigue activa dentro de una semana" do
    get plan_week_path(plan_weeks(:s1))

    assert_select "aside#sidebar nav a[aria-current=page]", /Plan/
  end

  test "arriba van Inicio, Repaso y Plan sueltos y luego los menús Kanji y Lecciones" do
    get plan_weeks_path

    assert_select "aside#sidebar nav > ul > li:not([data-nav-group]) > a[href]", 3 do |links|
      assert_equal [ root_path, review_path, plan_weeks_path ], links.map { |a| a["href"] }
    end
    assert_select "aside#sidebar nav > ul > li[data-nav-group] > button", 2 do |buttons|
      # Sin el furigana del menú (rt y rp), que es aparte.
      labels = buttons.map { |b| b.dup.tap { |copy| copy.css("rt, rp").each(&:remove) }.text.squish }
      assert_equal [ "漢字 Kanji", "課 Lecciones" ], labels
    end
  end

  test "el menú Kanji queda en Kanji, Palabras, Piezas y Distinguir (Sabidos, Pendientes y Difíciles son filtros)" do
    get plan_weeks_path

    assert_select "#nav-group-kanji_menu" do
      assert_select "a", 4 do |links|
        assert_equal [ kanjis_path, words_path, components_path, confusable_groups_path ], links.map { |a| a["href"] }
      end
      [ known_kanjis_path, pending_kanjis_path, difficult_kanjis_path ].each do |path|
        assert_select "a[href=?]", path, count: 0
      end
    end
  end

  test "el menú Lecciones lista las que tienen contenido y enlaza a todas" do
    Minna::Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))
    get plan_weeks_path

    assert_select "#nav-group-lessons" do
      assert_select "a[href=?]", lesson_path(lessons(:l08)), /L08.*Prueba de importación/m
      assert_select "a[href=?]", lesson_path(lessons(:l01)), count: 0
      assert_select "a[href=?]", lessons_path, /Todas las lecciones/
    end
  end

  test "los menús son botones accesibles; solo se abre el de la sección actual" do
    get kanjis_path

    assert_select "button[aria-controls=nav-group-kanji_menu][aria-expanded=true]"
    assert_select "#nav-group-kanji_menu:not([hidden]) a[aria-current=page]", /Kanji/
    assert_select "button[aria-controls=nav-group-lessons][aria-expanded=false]"
    assert_select "#nav-group-lessons[hidden]"
  end

  test "un menú que se dejó abierto sigue abierto" do
    cookies[:nav_group_lessons] = "1"
    get plan_weeks_path

    assert_select "button[aria-controls=nav-group-lessons][aria-expanded=true]"
    assert_select "#nav-group-lessons:not([hidden])"
    assert_select "#nav-group-kanji_menu[hidden]"
  end

  test "«Todas las lecciones» solo está activa en el índice" do
    Minna::Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))
    get lesson_path(lessons(:l08))

    assert_select "#nav-group-lessons a[aria-current=page]", count: 1
    assert_select "#nav-group-lessons a[aria-current=page][href=?]", lesson_path(lessons(:l08))
  end

  test "en una lección que no está en la lista, el menú Lecciones sigue activo y abierto" do
    get lesson_path(lessons(:l09))

    assert_select "button[aria-controls=nav-group-lessons][aria-expanded=true]"
    assert_select "li[data-nav-group] > a[href=?][aria-current=true]", lessons_path
    assert_select "#nav-group-lessons a[aria-current=page]", count: 0
  end

  test "con el menú colapsado, el icono del grupo enlaza a su índice" do
    get root_path

    assert_select "li[data-nav-group] > a[href=?][title=Kanji]", kanjis_path
    assert_select "li[data-nav-group] > a[href=?][title=Lecciones]", lessons_path
  end

  test "renderiza el sidebar colapsado según la cookie, sin esperar al JS" do
    get root_path
    assert_select "body[data-collapsed]", count: 0
    assert_select "button[data-sidebar-target=toggle][aria-expanded=true]"

    cookies[:sidebar_collapsed] = "1"
    get root_path
    assert_select "body[data-collapsed]"
    assert_select "button[data-sidebar-target=toggle][aria-expanded=false]"
  end
end
