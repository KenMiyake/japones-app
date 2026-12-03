# typed: true

module KanjiStudy
  # Kanji difíciles: los que tienen alguna tarjeta (Leer o Escribir) que se falla una y
  # otra vez (las "leeches" de srs, ver Srs::Card.leeches). Una fila por kanji, con sus tarjetas falladas, primero
  # los más olvidados y, a igualdad, los más fallados en los últimos 7 días. No se suman: un
  # "again" en repaso cuenta como olvido y como fallo reciente a la vez.
  #
  #   DifficultKanjis.new.rows  # => [Row(kanji: 階, cards: [Leer, Escribir], agains: {id => 2}), …]
  #   DifficultKanjis.new.count # => 3
  class DifficultKanjis
    # agains: "again" de cada tarjeta en la última semana (card_id => n).
    Row = Data.define(:kanji, :cards, :agains) do
      def recent_agains(card = nil) = card ? agains.fetch(card.id, 0) : agains.values.sum
      def lapses = cards.sum(&:lapses)
    end

    def initialize(now: Time.current)
      @now = now
    end

    def rows
      cards = difficult_cards.to_a
      return [] if cards.empty?

      agains = Srs::Review.recent_agains(@now).where(card_id: cards.map(&:id)).group(:card_id).count
      kanjis = Kanji.includes(:plan_week).where(id: cards.map(&:reviewable_id).uniq).index_by(&:id)

      cards.group_by(&:reviewable_id).map do |kanji_id, kanji_cards|
        Row.new(kanji: kanjis.fetch(kanji_id),
                cards: kanji_cards.sort_by { |card| card.new_rank || 0 },
                agains: agains.slice(*kanji_cards.map(&:id)))
      end.sort_by { |row| [ -row.lapses, -row.recent_agains, row.kanji.character ] }
    end

    def count
      difficult_cards.distinct.count(:reviewable_id)
    end

    # Subconsulta con los ids de los kanji difíciles: Kanji.where(id: DifficultKanjis.new.kanji_ids)
    def kanji_ids
      difficult_cards.select(:reviewable_id)
    end

    private

    def difficult_cards
      Srs::Card.leeches(@now).where(reviewable_type: Kanji.polymorphic_name)
    end
  end
end
