# typed: true

module KanjiStudy
  # Lee los pares y familias que se confunden de la guía (Material-Japones/kanji/metodo.md,
  # §5 «Tus tarjetas», apartado «Pares y familias confundibles»):
  #
  #   人 / 入 · 日 / 目 / 白 · … · 語 / 話.
  #
  # Devuelve cada familia como una lista de kanji: [["人", "入"], ["日", "目", "白"], …].
  class ConfusableFamiliesParser
    def self.parse_file(path)
      new(File.read(path, encoding: "UTF-8")).parse
    end

    def initialize(markdown)
      @markdown = markdown.delete("\r")
    end

    def parse
      section = @markdown[/^##\s+5\.[^\n]*\n(.*?)(?=^##\s+\d+\.|\z)/m, 1].to_s
      block = section[/^###\s+Pares y familias[^\n]*\n(.*?)(?=^###|\z)/mi, 1] or
        raise ArgumentError, "no encuentro «### Pares y familias…» en el §5 de metodo.md"
      line = block.lines.find { |text| text.include?("/") && text.include?("·") } or
        raise ArgumentError, "no encuentro la lista de pares en el §5 de metodo.md"

      line.split("·").map { |family| family.scan(/\p{Han}/).uniq }.select { |family| family.size >= 2 }
    end
  end
end
