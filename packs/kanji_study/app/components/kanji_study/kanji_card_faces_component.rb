# typed: true

module KanjiStudy
  # Caras de las tarjetas de un kanji (registrado en Srs::CardFaces).
  #
  # - Leer (read): el kanji → significado, lecturas, frase de ejemplo, palabras y mnemotecnia.
  # - Escribir (write): clave (o significado), lecturas y la frase con hueco (o, si no hay,
  #   una palabra con hueco) → el kanji, su palabra ancla, sus piezas, la mnemotecnia y el
  #   orden de trazos. Se escribe en papel antes de girar.
  class KanjiCardFacesComponent < Srs::CardFacesComponent
    WORDS_SHOWN = 4

    def self.type_label(card)
      I18n.t("kanji_study.card_types.#{card.card_type}")
    end

    def self.short_label(card)
      card.reviewable.character
    end

    private

    def kanji
      reviewable
    end

    def read?
      @card.card_type == "read"
    end

    def words
      @words ||= kanji.words.ordered.limit(WORDS_SHOWN).to_a
    end

    # La primera palabra con el kanji tapado: 食事 → ＿事 (しょくじ).
    def word_with_gap
      word = words.first or return
      [ word.text.gsub(kanji.character, "＿"), word.reading ]
    end

    def readings_line
      safe_join([ kanji.on_readings.map(&:to_s).join("、").presence,
                  kanji.kun_readings.map(&:to_s).join("、").presence ].compact, "　")
    end
  end
end
