# typed: true

module KanjiStudy
  # Convierte las lecturas tal como las escribe la guía al texto que entiende
  # Kanji#on_readings_text / #kun_readings_text:
  #
  #   GuideReadings.on("カ・ケ")              # => "カ、ケ"
  #   GuideReadings.kun("おく(る)、やしろ (rara)") # => "おく.る"
  #
  # Lo que no es una lectura limpia ("(カ)", notas entre paréntesis) se ignora.
  module GuideReadings
    ON = /\A[\p{Katakana}ー]+\z/
    KUN = /\A[\p{Hiragana}ー]+(\.\p{Hiragana}+)?\z/

    def self.on(text)
      clean(text, ON)
    end

    def self.kun(text)
      clean(text, KUN)
    end

    def self.clean(text, valid)
      text.to_s.split(/[・、,]/).map { |token| token.strip.sub(/\((.+?)\)\z/, '.\1') }
          .select { |token| token.match?(valid) }.join("、")
    end
    private_class_method :clean
  end
end
