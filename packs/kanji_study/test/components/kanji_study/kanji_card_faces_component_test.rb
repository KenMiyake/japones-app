# typed: false

require "test_helper"

module KanjiStudy
  class KanjiCardFacesComponentTest < ViewComponent::TestCase
    setup do
      @kanji = kanjis(:taberu)
    end

    def card(type)
      Srs::Card.new(reviewable: @kanji, card_type: type)
    end

    test "Leer: el kanji en el anverso; lecturas, significado y palabras en el reverso" do
      render_inline KanjiCardFacesComponent.new(card: card("read"), side: :front)
      assert_text "食"
      assert_no_text "comer"

      render_inline KanjiCardFacesComponent.new(card: card("read"), side: :back)
      assert_text "comer"
      assert_text "ショク"
      assert_text "食事"
    end

    test "Escribir: significado y palabra con hueco; el kanji en el reverso" do
      render_inline KanjiCardFacesComponent.new(card: card("write"), side: :front)
      assert_text "comer"
      assert_text "＿事"
      assert_no_selector ".kanji-guide"

      render_inline KanjiCardFacesComponent.new(card: card("write"), side: :back)
      assert_selector ".kanji-guide", text: "食"
      assert_selector "a[href^='https://www.kanshudo.com/kanji/']"
    end

    test "nombres para listas" do
      assert_equal "Escribir", KanjiCardFacesComponent.type_label(card("write"))
      assert_equal "食", KanjiCardFacesComponent.short_label(card("read"))
    end

    test "Distinguir: los significados y la pista; luego cada kanji" do
      group_card = Srs::Card.new(reviewable: confusable_groups(:hito_taberu), card_type: "distinguish")

      render_inline ConfusableGroupCardFacesComponent.new(card: group_card, side: :front)
      assert_text "persona"
      assert_text "Pista de prueba."
      assert_no_text "人"

      render_inline ConfusableGroupCardFacesComponent.new(card: group_card, side: :back)
      assert_selector ".kanji-guide", text: "人"
      assert_selector ".kanji-guide", text: "食"
    end
  end
end
