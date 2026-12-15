# typed: false

require "test_helper"

module Minna
  class LessonsControllerTest < ActionDispatch::IntegrationTest
    setup do
      Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))
    end

    test "la lista enlaza las lecciones con contenido y agrupa las demás en una línea" do
      get lessons_path

      assert_response :success
      assert_select "a[href=?]", lesson_path(lessons(:l08)), /Prueba de importación/
      assert_select "main a[href=?]", lesson_path(lessons(:l01)), count: 0
      assert_select "li[id^=lesson_]", count: 1
      assert_select "#unwritten_lessons", text: "L01, L09–L10 · sin escribir"
      assert_select "aside#sidebar nav a[aria-current=page][href=?]", lessons_path, /Todas las lecciones/
    end

    test "la lección muestra sus secciones" do
      get lesson_path(lessons(:l08))

      assert_response :success
      assert_select "h1", "Prueba de importación"
      assert_select "section#kanji h2", "Kanji"
      assert_select "section#kanji a[href=?]", kanji_path(kanjis(:hito))
      assert_select "section#vocabulary", /お土産/
      assert_select "section#vocabulary a[data-edit-only][href=?]", edit_vocabulary_entry_path(VocabularyEntry.find_by!(term: "料理")), "Añadir lectura"
      # Un solo aviso para las palabras sin lectura, no uno por fila.
      assert_select "section#vocabulary #vocabulary_missing_readings", /2 palabras todavía no tienen lectura/
      assert_select "section#vocabulary li", text: /sin lectura/, count: 0
      assert_select "section#checklist", /1 de 3/
      assert_select "section#checklist [data-edit-only]", count: 0
      assert_select "section#grammar h3", "い-adjetivos"
      assert_select "section#map", /Adjetivos y cómo describir cosas/
      assert_select "section#map li[id^=map_point_]", count: 3
      # Cada punto ofrece los tres estados; el suyo va marcado (uno de cada en la guía de prueba).
      assert_select "section#map li[id^=map_point_] button[aria-pressed=true]", count: 3
      assert_select "section#map button[aria-pressed=true]", text: "Pendiente", count: 1
    end

    test "las secciones son pestañas accesibles y, sin JavaScript, se ven todas" do
      KanjiStudy::CardSync.sync_all

      get lesson_path(lessons(:l08))

      assert_select "[role=tablist] a[role=tab]", count: 6 do |tabs|
        assert_equal %w[Kanji Vocabulario Tarjetas Checklist Gramática Mapa], tabs.map(&:text)
      end
      assert_select "a[role=tab][aria-selected=true]", count: 1
      assert_select "a#tab-kanji[href='#kanji'][aria-controls=kanji][aria-selected=true][tabindex='0']"
      assert_select "a#tab-checklist[aria-selected=false][tabindex='-1']"
      assert_select "section#kanji[role=tabpanel][aria-labelledby=tab-kanji]"
      assert_select "section#tarjetas[role=tabpanel][aria-labelledby=tab-tarjetas]"
      # El servidor oculta los paneles no elegidos; sin JavaScript, el <noscript> los muestra.
      assert_select "section[role=tabpanel]", count: 6
      assert_select "section#kanji[data-tab-inactive]", count: 0
      assert_select "section[role=tabpanel][data-tab-inactive]", count: 5
      assert_select "noscript", /\[data-tab-inactive\] *\{ *display: *block/
    end

    test "la acción principal de la cabecera abre la pestaña Tarjetas" do
      KanjiStudy::CardSync.sync_all

      get lesson_path(lessons(:l08))

      assert_select "header a[href='#tarjetas'][data-action='tabs#select']:not([hidden])", "Estudiar tarjetas"

      get lesson_path(lessons(:l08), tab: "tarjetas")
      assert_select "header a[hidden]", "Estudiar tarjetas"
    end

    test "?tab= elige la pestaña abierta; si no existe, la primera" do
      KanjiStudy::CardSync.sync_all

      get lesson_path(lessons(:l08), tab: "tarjetas")
      assert_select "a[role=tab][aria-selected=true]", "Tarjetas"
      assert_select "section#tarjetas[data-tab-inactive]", count: 0
      assert_select "section#kanji[data-tab-inactive]"

      get lesson_path(lessons(:l08), tab: "nada")
      assert_select "a[role=tab][aria-selected=true]", "Kanji"
    end

    test "la pestaña Tarjetas muestra la siguiente tarjeta y, al valorarla, vuelve a la pestaña abierta con la otra" do
      KanjiStudy::CardSync.sync_all
      first = KanjiStudy::Kanji.find_by!(character: "食").srs_cards.find_by!(card_type: "read")

      get lesson_path(lessons(:l08))

      assert_select "header a[role=tab][href='#tarjetas']", "Tarjetas"
      assert_select "section#vocabulary + section#tarjetas"
      assert_select "section#tarjetas #card_#{first.id}"
      assert_select "meta[name=turbo-refresh-scroll][content=preserve]"
      return_to = css_select("section#tarjetas #card_#{first.id} input[name=return_to]").first["value"]

      post review_answers_path, params: { card_id: first.id, rating: "good", return_to: }
      assert_redirected_to lesson_path(lessons(:l08), tab: "tarjetas", anchor: "tarjetas")

      # Turbo sigue la redirección sin el ancla: ?tab= deja abierta la pestaña Tarjetas.
      get lesson_path(lessons(:l08), tab: "tarjetas")
      write = KanjiStudy::Kanji.find_by!(character: "食").srs_cards.find_by!(card_type: "write")
      assert_select "a[role=tab][aria-selected=true]", "Tarjetas"
      assert_select "section#tarjetas #card_#{write.id}"
    end

    test "Deshacer en la lección deshace su último repaso, no uno de /review, y vuelve a la sección" do
      KanjiStudy::CardSync.sync_all
      lesson_card = KanjiStudy::Kanji.find_by!(character: "食").srs_cards.find_by!(card_type: "read")
      other_card = KanjiStudy::Kanji.find_by!(character: "間").srs_cards.find_by!(card_type: "read") # no está en L08
      post review_answers_path, params: { card_id: lesson_card.id, rating: "good" }
      post review_answers_path, params: { card_id: other_card.id, rating: "good" } # en /review, después

      get lesson_path(lessons(:l08))
      assert_select "section#tarjetas", /Último: *食 *· Leer · Bien/
      token = css_select("section#tarjetas form[action='#{review_undo_path}'] input[name=review]").first["value"]

      post review_undo_path, params: { review: token, return_to: lesson_path(lessons(:l08), tab: "tarjetas", anchor: "tarjetas") }

      assert_redirected_to lesson_path(lessons(:l08), tab: "tarjetas", anchor: "tarjetas")
      assert lesson_card.reload.state_new?
      assert other_card.reload.state_learning?, "el repaso de /review sigue ahí"
      follow_redirect!
      assert_select "section#tarjetas", text: /Último:/, count: 0
    end

    test "una lección sin contenido lo dice" do
      get lesson_path(lessons(:l09))

      assert_response :success
      assert_select "p", /todavía no tiene contenido/
    end

    test "una lección que no existe da 404" do
      get "/lessons/L99"

      assert_response :not_found
    end
  end
end
