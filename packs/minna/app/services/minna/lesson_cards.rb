# typed: true

module Minna
  # Las tarjetas de repaso (pack srs) de una lección: Leer y Escribir de sus kanji (las de
  # KanjiStudy::CardSync) y Leer de su vocabulario. Se estudian en la propia lección, de una
  # en una, y lo estudiado vuelve solo en /review cuando vence.
  #
  #   cards = Minna::LessonCards.new(lesson)
  #   cards.next_card    # la siguiente pendiente (ver abajo), o nil si está todo al día
  #   cards.counts       # { due: 1, new: 12, learning: 2, review: 20 }
  #   cards.next_due_at  # cuándo vence la próxima que aún no venció
  #   cards.last_review  # el último repaso de una tarjeta de la lección (para deshacerlo)
  #
  # Orden: primero las vencidas (la más atrasada primero); luego las nuevas, los kanji por
  # new_rank y después las palabras en el orden del vocabulario; y, cuando no queda nada,
  # las que están aprendiéndose y vencen pronto (Srs::ReviewQueue::LEARN_AHEAD), como en
  # /review. Una lección tiene pocas decenas de tarjetas: se cargan todas de una vez.
  class LessonCards
    KANJI = "KanjiStudy::Kanji"
    WORD = "KanjiStudy::Word"
    LEARNING_STATES = %w[learning relearning].freeze

    attr_reader :lesson, :now

    def initialize(lesson, now: Time.current)
      @lesson = lesson
      @now = now
    end

    def any?
      cards.any?
    end

    def next_card
      return @next_card if defined?(@next_card)

      @next_card = by_due(due).first || new_cards.first ||
                   by_due(learning.select { |card| card.due_at <= now + Srs::ReviewQueue::LEARN_AHEAD }).first
    end

    # Cada tarjeta cae en un solo grupo: vencidas, nuevas, aprendiéndose (aún no vencidas) y
    # al día (en repaso, aún no vencidas).
    def counts
      { due: due.size, new: unseen.size, learning: learning.size,
        review: cards.count { |card| card.state_review? && card.due_at > now } }
    end

    # Kanji de la lección que aún no se han visto (su tarjeta Leer sigue nueva).
    def unseen_kanji_count
      unseen.select { |card| card.reviewable_type == KANJI && card.card_type == "read" }.map(&:reviewable_id).uniq.size
    end

    def next_due_at
      cards.reject(&:state_new?).map(&:due_at).select { |due_at| due_at > now }.min
    end

    def last_review
      return @last_review if defined?(@last_review)

      @last_review = Srs::Review.where(card_id: cards.map(&:id)).includes(card: :reviewable)
                                .order(:reviewed_at, :id).last
    end

    # Las nuevas, en el orden en que se estudian.
    def new_cards
      kanji, words = unseen.partition { |card| card.reviewable_type == KANJI }
      kanji.sort_by { |card| [ card.new_rank || Float::INFINITY, card.id ] } +
        words.sort_by { |card| [ word_order.fetch(card.reviewable_id), card.id ] }
    end

    private

    def cards
      @cards ||= Srs::Card.where(reviewable_type: KANJI, reviewable_id: kanji_ids)
                          .or(Srs::Card.where(reviewable_type: WORD, reviewable_id: word_order.keys)).to_a
    end

    def due
      cards.select { |card| !card.state_new? && card.due_at <= now }
    end

    def unseen
      cards.select(&:state_new?)
    end

    def learning
      cards.select { |card| LEARNING_STATES.include?(card.state) && card.due_at > now }
    end

    def by_due(list)
      list.sort_by { |card| [ card.due_at, card.id ] }
    end

    def kanji_ids
      KanjiEntry.where(kanji_section_id: section_ids(KanjiSection)).where.not(kanji_id: nil).select(:kanji_id)
    end

    # { word_id => posición }, en el orden en que se ve el vocabulario: por grupo y posición.
    def word_order
      @word_order ||= VocabularyEntry.where(vocabulary_section_id: section_ids(VocabularySection))
                                     .where.not(word_id: nil)
                                     .in_order_of(:group, VocabularySection::GROUPS).order(:position, :id)
                                     .pluck(:word_id).uniq.each_with_index.to_h
    end

    def section_ids(type)
      LessonSection.of_lesson(lesson).where(sectionable_type: type.name).select(:sectionable_id)
    end
  end
end
