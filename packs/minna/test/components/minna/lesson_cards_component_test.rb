# typed: false

require "test_helper"

module Minna
  class LessonCardsComponentTest < ViewComponent::TestCase
    setup do
      @now = Time.zone.local(2026, 12, 1, 10)
      Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))
      @lesson = lessons(:l08)
    end

    def render_cards(now: @now)
      travel_to(now) { render_inline LessonCardsComponent.new(cards: LessonCards.new(@lesson, now:)) }
    end

    test "muestra el resumen y una sola tarjeta, que vuelve a la sección" do
      render_cards

      assert_selector "section#tarjetas h2", text: "Tarjetas"
      assert_selector "#lesson_card_counts", text: /Nuevas\s*\d+/
      assert_no_selector "#lesson_card_counts", text: /Vencidas/
      assert_selector "[data-controller=reveal]", count: 1
      assert_selector "[data-controller=reveal][tabindex='0']"
      assert_selector "input[name=return_to][value='/lessons/L08#tarjetas']", visible: :all, count: 4
    end

    test "sin nada pendiente: todo al día y cuándo vuelve la próxima" do
      Srs::Card.update_all(state: "review", due_at: @now + 2.days)

      render_cards

      assert_text "Todo al día."
      assert_text "La próxima vuelve el"
      assert_no_selector "[data-controller=reveal]"
    end

    test "una lección sin tarjetas no muestra la sección" do
      render_inline LessonCardsComponent.new(cards: LessonCards.new(lessons(:l09)))

      assert_no_selector "section"
    end
  end
end
