# typed: true

module Minna
  module LessonsHelper
    # Kanji, quizá con okurigana, y su lectura entre corchetes: お父[とう]さん, 教える[おしえる].
    FURIGANA = /(\p{Han}+)(\p{Hiragana}*)\[([\p{Hiragana}\p{Katakana}ー]+)\]/

    # Una pestaña de la lección: su ancla, su título y lo que se renderiza dentro.
    Tab = Struct.new(:key, :title, :content)

    # La pestaña Tarjetas va después del vocabulario.
    CARDS_AFTER = "vocabulary"

    # La furigana de la guía como <ruby>: la lectura pequeña sobre el kanji. Si la lectura
    # termina con el okurigana (教える[おしえる]), el ruby cubre solo el kanji.
    def furigana(text)
      return if text.blank?

      ERB::Util.html_escape(text).to_str.gsub(FURIGANA) do
        match = T.must(Regexp.last_match)
        kanji = match[1].to_s
        okurigana = match[2].to_s
        reading = match[3].to_s
        if okurigana.present? && reading.length > okurigana.length && reading.end_with?(okurigana)
          "<ruby>#{kanji}<rt>#{reading.delete_suffix(okurigana)}</rt></ruby>#{okurigana}"
        else
          "<ruby>#{kanji}#{okurigana}<rt>#{reading}</rt></ruby>"
        end
      end.html_safe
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
  end
end
