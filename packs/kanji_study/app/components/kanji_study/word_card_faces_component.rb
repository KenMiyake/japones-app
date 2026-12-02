# typed: true

module KanjiStudy
  # Caras de la tarjeta Leer de una palabra (registrado en Srs::CardFaces).
  #
  # La palabra sola, sin lectura → la lectura, el significado y sus kanji, cada uno enlazado
  # a su ficha. Si la palabra se escribe solo en kana, el anverso pregunta solo qué significa.
  class WordCardFacesComponent < Srs::CardFacesComponent
    def self.type_label(card)
      I18n.t("kanji_study.card_types.#{card.card_type}")
    end

    def self.short_label(card)
      card.reviewable.text
    end

    private

    def word
      reviewable
    end

    def kana_only?
      word.text.match?(Word::KANA)
    end

    def kanjis
      @kanjis ||= word.kanjis.to_a
    end
  end
end
