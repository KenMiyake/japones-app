# typed: false

require "test_helper"

module KanjiStudy
  class WordCardFacesComponentTest < ViewComponent::TestCase
    def card(word)
      Srs::Card.new(reviewable: word, card_type: "read")
    end

    test "anverso: la palabra sola, sin lectura ni significado" do
      render_inline WordCardFacesComponent.new(card: card(words(:shokuji)), side: :front)

      assert_selector "p.font-kanji[lang=ja]", text: "食事"
      assert_text "¿Cómo se lee y qué significa?"
      assert_no_text "しょくじ"
      assert_no_text "comida"
    end

    test "reverso: lectura, significado y sus kanji enlazados a su ficha" do
      render_inline WordCardFacesComponent.new(card: card(words(:shokuji)), side: :back)

      assert_text "しょくじ"
      assert_text "comida"
      assert_selector "a[href='#{Rails.application.routes.url_helpers.kanji_path(kanjis(:taberu))}']", text: /食\s*comer/
    end

    test "una palabra solo en kana pregunta solo qué significa y no repite la lectura" do
      word = Word.create!(text: "みやげ", reading: "みやげ", meaning_es: "recuerdo")

      render_inline WordCardFacesComponent.new(card: card(word), side: :front)
      assert_text "¿Qué significa?"

      render_inline WordCardFacesComponent.new(card: card(word), side: :back)
      assert_selector "p", text: "みやげ", count: 0
      assert_text "recuerdo"
    end

    test "nombres para listas" do
      assert_equal "Leer", WordCardFacesComponent.type_label(card(words(:shokuji)))
      assert_equal "食事", WordCardFacesComponent.short_label(card(words(:shokuji)))
    end
  end
end
