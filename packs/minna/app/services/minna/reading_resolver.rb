# typed: true

module Minna
  # Saca el texto y la lectura de un término de la guía, escrito con furigana entre
  # corchetes: "お土産[みやげ]" → ["お土産", "おみやげ"].
  #
  # Lo que no trae furigana se intenta deducir:
  # - kana sola: es su propia lectura (スマホ, ある);
  # - un trozo de kanji ya conocido (otra palabra de la lección o de kanji_study);
  # - kanji + okurigana con una lectura kun registrada (貸す → か·す);
  # - furigana solo de la parte nueva: "送料無料[むりょう]" con 送料 conocido.
  # Si algo queda sin resolver (PC, LINE, un kanji sin lectura), la lectura es nil.
  class ReadingResolver
    FURIGANA = /\[([^\]]+)\]/
    TOKEN = /(\p{Han}+)(?:\[([^\]]+)\])?|([\p{Hiragana}\p{Katakana}ー])|(.)/

    # Lectura kun registrada en kanji_study para un kanji y su okurigana: (貸, す) → か.
    def self.registered_kun(character, okurigana)
      KanjiStudy::KanjiReading.joins(:kanji)
                              .where(kind: "kun", okurigana:, kanjis: { character: })
                              .pick(:kana)
    end

    # known: texto → lectura (se completa con cada término resuelto).
    # kun_lookup: ->(kanji, okurigana) { kana } para deducir 貸す; por defecto, kanji_study.
    def initialize(known: {}, kun_lookup: nil)
      @known = known
      @kun_lookup = kun_lookup || self.class.method(:registered_kun)
    end

    # Devuelve [texto, lectura o nil] y recuerda la lectura para los términos siguientes.
    def resolve(raw)
      text = raw.gsub(FURIGANA, "").strip
      reading = @known[text] || reading_from_parts(raw) || reading_from_okurigana(text)
      @known[text] = reading if reading
      [ text, reading ]
    end

    private

    def reading_from_parts(raw)
      reading = +""
      raw.scan(TOKEN) do |han, furigana, kana, other|
        if han
          part = furigana ? with_known_prefix(han, furigana) : @known[han]
          return nil unless part

          reading << part
        elsif kana
          reading << kana
        elsif !other.match?(/[\s〜～]/)
          return nil # letras latinas, números…
        end
      end
      reading.presence
    end

    # La furigana cubre todo el trozo de kanji, salvo que su comienzo sea una palabra ya
    # conocida: entonces cubre solo lo que sigue.
    def with_known_prefix(han, furigana)
      (han.length - 1).downto(1) do |size|
        prefix = @known[han[0, size]]
        return prefix + furigana if prefix
      end
      furigana
    end

    def reading_from_okurigana(text)
      match = text.match(/\A(\p{Han})(\p{Hiragana}+)\z/) or return
      kana = @kun_lookup.call(match[1], match[2]) or return
      kana + match[2]
    end
  end
end
