# typed: false

require "test_helper"

module Minna
  class LessonsControllerTest < ActionDispatch::IntegrationTest
    setup do
      Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))
    end

    test "la lista enlaza las lecciones con contenido y marca las demás como sin escribir" do
      get lessons_path

      assert_response :success
      assert_select "a[href=?]", lesson_path(lessons(:l08)), /Prueba de importación/
      assert_select "a[href=?]", lesson_path(lessons(:l01)), count: 0
      assert_select "aside#sidebar nav a[aria-current=page]", /Lecciones/
    end

    test "la lección muestra sus secciones" do
      get lesson_path(lessons(:l08))

      assert_response :success
      assert_select "h1", "Prueba de importación"
      assert_select "section#kanji h2", "Kanji"
      assert_select "section#kanji a[href=?]", kanji_path(kanjis(:hito))
      assert_select "section#vocabulary", /お土産/
      assert_select "section#vocabulary a[href=?]", edit_vocabulary_entry_path(VocabularyEntry.find_by!(term: "料理")), "Añadir lectura"
      assert_select "section#checklist", /1 de 3/
    end

    test "la sección Tarjetas muestra la siguiente tarjeta y, al valorarla, vuelve a la sección con la otra" do
      KanjiStudy::CardSync.sync_all
      first = KanjiStudy::Kanji.find_by!(character: "食").srs_cards.find_by!(card_type: "read")

      get lesson_path(lessons(:l08))

      assert_select "header a[href='#tarjetas']", "Tarjetas"
      assert_select "section#vocabulary + section#tarjetas"
      assert_select "section#tarjetas #card_#{first.id}"
      assert_select "meta[name=turbo-refresh-scroll][content=preserve]"

      post review_answers_path, params: { card_id: first.id, rating: "good", return_to: lesson_path(lessons(:l08), anchor: "tarjetas") }
      assert_redirected_to lesson_path(lessons(:l08), anchor: "tarjetas")

      follow_redirect!
      write = KanjiStudy::Kanji.find_by!(character: "食").srs_cards.find_by!(card_type: "write")
      assert_select "section#tarjetas #card_#{write.id}"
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
