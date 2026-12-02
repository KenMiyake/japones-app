# typed: false

require "test_helper"

module Minna
  # La lección L08 de la guía de prueba: kanji 人 (de referencia, sin tarjetas) y 食 (del
  # plan: Leer y Escribir) y su vocabulario, cada palabra con su tarjeta Leer.
  class LessonCardsTest < ActiveSupport::TestCase
    setup do
      @now = Time.zone.local(2026, 12, 1, 10)
      KanjiStudy::CardSync.sync_all(now: @now)
      Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))
      @lesson = lessons(:l08)
    end

    def lesson_cards(now: @now)
      LessonCards.new(@lesson, now:)
    end

    def label(card)
      [ card.reviewable.try(:character) || card.reviewable.text, card.card_type ]
    end

    def word_card(text)
      KanjiStudy::Word.find_by!(text:).srs_cards.sole
    end

    test "las nuevas: los kanji por new_rank y después las palabras en el orden del vocabulario" do
      labels = lesson_cards.new_cards.map { |card| label(card) }

      assert_equal [ [ "食", "read" ], [ "食", "write" ], [ "食べる", "read" ], [ "貸す", "read" ] ], labels.first(4)
      assert_operator labels.index([ "です", "read" ]), :<, labels.index([ "お土産", "read" ]), "verbos antes que alta frecuencia"
      assert_not_includes labels.map(&:first), "間", "un kanji de otra lección no entra"
    end

    test "next_card: primero las vencidas, la más atrasada primero" do
      assert_equal [ "食", "read" ], label(lesson_cards.next_card)

      older = word_card("お土産")
      older.update!(state: "review", due_at: @now - 2.days)
      word_card("貸す").update!(state: "review", due_at: @now - 1.hour)

      assert_equal older, lesson_cards.next_card
    end

    test "sin vencidas ni nuevas, adelanta las que se están aprendiendo y vencen pronto" do
      Srs::Card.update_all(state: "review", due_at: @now + 3.days)
      learning = word_card("貸す")
      learning.update!(state: "learning", due_at: @now + 10.minutes)

      assert_equal learning, lesson_cards.next_card
      assert_nil lesson_cards(now: @now - 1.hour).next_card
    end

    test "cuenta vencidas, nuevas, aprendiéndose y al día, sin solaparse" do
      cards = lesson_cards
      total = cards.counts[:new]
      word_card("貸す").update!(state: "review", due_at: @now - 1.minute)
      word_card("お土産").update!(state: "learning", due_at: @now + 10.minutes)
      word_card("食べる").update!(state: "review", due_at: @now + 3.days)

      assert_equal({ due: 1, new: total - 3, learning: 1, review: 1 }, lesson_cards.counts)
      assert_equal @now + 10.minutes, lesson_cards.next_due_at
    end

    test "las tarjetas de palabras no entran en la cola de nuevas de /review" do
      new_cards = Srs::ReviewQueue.new(now: @now).new_cards

      assert new_cards.any?
      assert new_cards.none? { |card| card.reviewable_type == "KanjiStudy::Word" }
    end

    test "una lección sin tarjetas" do
      assert_not LessonCards.new(lessons(:l09), now: @now).any?
    end
  end
end
