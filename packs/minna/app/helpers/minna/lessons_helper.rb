# typed: true

module Minna
  module LessonsHelper
    FURIGANA = /(\p{Han}+)\[([\p{Hiragana}\p{Katakana}ー]+)\]/

    # La furigana de la guía ("お父[とう]さん") como <ruby>: la lectura pequeña sobre el kanji.
    def furigana(text)
      return if text.blank?

      ERB::Util.html_escape(text).to_str.gsub(FURIGANA) do
        "<ruby>#{Regexp.last_match(1)}<rt>#{Regexp.last_match(2)}</rt></ruby>"
      end.html_safe
    end
  end
end
