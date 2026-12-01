# typed: true

module KanjiStudy
  # Lee la ficha de los kanji de la guía (Material-Japones/kanji/anki/kanji.txt): un archivo
  # de importación de Anki, separado por tabuladores, con una línea "#columns:" que nombra
  # las columnas. No toca la base de datos: el GuideImporter decide qué completar.
  #
  # Los campos no van entre comillas (las frases pueden traer "), así que se separa solo
  # por tabuladores.
  class GuideKanjiParser
    Row = Data.define(:character, :keyword, :story, :anchor_word, :anchor_reading, :sentence, :cloze,
                      :translation, :on_text, :kun_text, :lesson_number, :similar)

    COLUMNS = {
      "Kanji" => :character, "Clave" => :keyword, "Historia" => :story, "Palabra" => :anchor_word,
      "Lectura" => :anchor_reading, "Frase" => :sentence, "FraseHueco" => :cloze, "FraseES" => :translation,
      "On" => :on_text, "Kun" => :kun_text, "Leccion" => :lesson_number, "Parecidos" => :similar
    }.freeze

    def self.parse_file(path)
      new(File.read(path, encoding: "UTF-8")).parse
    end

    def initialize(text)
      @lines = text.delete_prefix("﻿").delete("\r").lines.map(&:chomp)
    end

    def parse
      header = @lines.find { |line| line.start_with?("#columns:") } or
        raise ArgumentError, "no encuentro la línea «#columns:» de kanji.txt"
      names = header.delete_prefix("#columns:").split("\t")
      missing = COLUMNS.keys - names
      raise ArgumentError, "faltan columnas en kanji.txt: #{missing.join(', ')}" if missing.any?

      @lines.reject { |line| line.start_with?("#") || line.strip.empty? }.filter_map do |line|
        values = names.zip(line.split("\t", -1)).to_h
        row(values) if values["Kanji"].to_s.strip.match?(/\A\p{Han}\z/)
      end
    end

    private

    def row(values)
      fields = COLUMNS.to_h { |column, field| [ field, values[column].to_s.strip.presence ] }
      fields[:lesson_number] = fields[:lesson_number]&.then { |code| code[/\AL(\d+)\z/, 1]&.to_i }
      fields[:similar] = fields[:similar].to_s.scan(/\p{Han}/)
      Row.new(**fields)
    end
  end
end
