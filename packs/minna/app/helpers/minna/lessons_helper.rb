# typed: true

module Minna
  module LessonsHelper
    # Una palabra con su lectura entre corchetes: お父[とう]さん, 教える[おしえる], 食べ物[たべもの].
    # Delante del corchete se captura todo el kana y kanji seguido; furigana decide qué parte
    # es la palabra (las partículas de alrededor quedan fuera).
    FURIGANA = /([\p{Han}\p{Hiragana}]*\p{Han}[\p{Han}\p{Hiragana}]*)\[([\p{Hiragana}\p{Katakana}ー]+)\]/
    KANJI_RUN = /(\p{Han}+)/

    # Una pestaña de la lección: su ancla, su título y lo que se renderiza dentro.
    Tab = Struct.new(:key, :title, :content)

    # Cómo se ve cada estado de un punto del mapa (Minna::MapPoint::STATUSES), en su orden.
    MAP_STATUS_LOOKS = {
      "green" => { label: "Dominado", dot: "bg-matcha", border: "border-matcha" },
      "yellow" => { label: "En progreso", dot: "bg-kincha", border: "border-kincha" },
      "red" => { label: "Pendiente", dot: "bg-shu", border: "border-shu" }
    }.freeze

    # La pestaña Tarjetas va después del vocabulario.
    CARDS_AFTER = "vocabulary"

    # La furigana de la guía como <ruby>, solo sobre los kanji: el kana de la palabra
    # (okurigana, お inicial) y las partículas de alrededor quedan fuera del ruby.
    #   教える[おしえる] → <ruby>教<rt>おし</rt></ruby>える
    #   食べ物[たべもの] → <ruby>食<rt>た</rt></ruby>べ<ruby>物<rt>もの</rt></ruby>
    def furigana(text)
      return if text.blank?

      ERB::Util.html_escape(text).to_str.gsub(FURIGANA) do
        match = T.must(Regexp.last_match)
        ruby_word(match[1].to_s, match[2].to_s)
      end.html_safe
    end

    # Una lista de compuestos separados por 、 con su furigana. Cada palabra no se parte
    # entre líneas (kinsoku): el salto solo cae tras un 、.
    def furigana_words(text)
      return if text.blank?

      words = text.split(/(?<=、)/)
      words.map { |word| %(<span class="whitespace-nowrap">#{furigana(word)}</span>) }.join.html_safe
    end

    # La clase de un bloque de texto con furigana: más interlineado para que el ruby no
    # choque con la línea de arriba (ver .furigana en application.css).
    def furigana_class(text)
      "furigana" if text.to_s.match?(FURIGANA)
    end

    # Las pestañas de la lección, en orden: sus secciones y, tras el vocabulario, Tarjetas
    # (solo si la lección tiene tarjetas).
    def lesson_tabs(sections, cards)
      sections.flat_map do |section|
        tab = Tab.new(section.key, section.title, section.sectionable)
        next [ tab ] unless section.key == CARDS_AFTER && cards.any?

        [ tab, Tab.new(LessonCardsComponent::ANCHOR, LessonCardsComponent::TITLE, LessonCardsComponent.new(cards:)) ]
      end
    end

    # Códigos de lecciones agrupados en tramos seguidos: "L08–L12, L14–L25".
    def lesson_code_ranges(lessons)
      lessons.slice_when { |a, b| b.number != a.number + 1 }.map do |run|
        run.one? ? run.first.code : "#{run.first.code}–#{run.last.code}"
      end.join(", ")
    end

    private

    # La parte de `base` que corresponde a `reading`: se prueban los trozos de más largo a
    # más corto (quitando kana por delante y por detrás) hasta que los kanji encajan con la
    # lectura y el kana coincide tal cual. Si nada encaja, el ruby va sobre todo el trozo
    # entre el primer y el último kanji.
    def ruby_word(base, reading)
      (0...base.length).each do |from|
        base.length.downto(from + 1) do |to|
          word = T.must(base[from...to])
          next unless word.match?(KANJI_RUN)

          ruby = aligned_ruby(word, reading) or next
          return "#{base[0...from]}#{ruby}#{base[to..]}"
        end
      end

      first = T.must(base.index(/\p{Han}/))
      last = T.must(base.rindex(/\p{Han}/))
      "#{base[0...first]}<ruby>#{base[first..last]}<rt>#{reading}</rt></ruby>#{base[(last + 1)..]}"
    end

    # El ruby de cada tramo de kanji de `word` si `reading` encaja con ella; si no, nil.
    def aligned_ruby(word, reading)
      parts = word.split(KANJI_RUN).reject(&:empty?)
      pattern = parts.map { |part| part.match?(KANJI_RUN) ? "(.+?)" : Regexp.escape(part) }.join
      match = reading.match(/\A#{pattern}\z/) or return

      readings = match.captures
      parts.map { |part| part.match?(KANJI_RUN) ? "<ruby>#{part}<rt>#{readings.shift}</rt></ruby>" : part }.join
    end
  end
end
