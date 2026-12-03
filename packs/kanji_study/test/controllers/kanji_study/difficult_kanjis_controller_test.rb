# typed: false

require "test_helper"

module KanjiStudy
  class DifficultKanjisControllerTest < ActionDispatch::IntegrationTest
    test "lista cada kanji que se resiste con sus tarjetas, su mnemotecnia y el enlace para reescribirla" do
      Srs::Card.for(kanjis(:taberu), :read).update!(state: "review", lapses: 2)
      write = Srs::Card.for(kanjis(:taberu), :write)
      Srs::Scheduler.new.review!(write, :again, now: 1.hour.ago)
      Srs::Card.for(kanjis(:aida), :read).update!(state: "review", lapses: 2) # sin mnemotecnia

      get difficult_kanjis_path

      assert_response :success
      assert_select "#difficult_kanjis > li", 2
      assert_select "li##{dom_id(kanjis(:taberu), :difficult)}" do
        assert_select "a[href=?]", kanji_path(kanjis(:taberu)), "食"
        assert_select "li", /Leer.*olvidada 2 veces/m
        assert_select "li", /Escribir.*1 fallo en los últimos 7 días/m
        assert_select ".mnemonic", "Un techo sobre algo bueno para comer."
        assert_select "a[href=?]", edit_kanji_path(kanjis(:taberu), anchor: "kanji_mnemonic"), "Reescribir la mnemotecnia"
      end
      assert_select "li##{dom_id(kanjis(:aida), :difficult)}" do
        assert_select ".mnemonic", /Todavía no hay mnemotecnia/
        assert_select "a", "Escribir una mnemotecnia"
      end
    end

    test "la ruta anterior /leeches lleva a /difficult" do
      get "/leeches"

      assert_redirected_to difficult_kanjis_path
    end

    test "sin kanji difíciles muestra un estado vacío amable" do
      get difficult_kanjis_path

      assert_response :success
      assert_select "#difficult_kanjis", 0
      assert_select "a[href=?]", review_path, "Ir al repaso"
      assert_select "p", /Ningún kanji se te resiste ahora mismo/
    end

    test "ya no está en el menú (es un filtro de Kanji) y el inicio avisa cuántos kanji se resisten" do
      get root_path
      assert_select "aside#sidebar a[href=?]", difficult_kanjis_path, count: 0
      assert_select "#home_difficult", 0

      Srs::Card.for(kanjis(:taberu), :read).update!(state: "review", lapses: 2)
      Srs::Card.for(kanjis(:taberu), :write).update!(state: "review", lapses: 3)
      get root_path

      assert_select "a#home_difficult[href=?]", difficult_kanjis_path, /1 kanji que se te resiste/
    end
  end
end
