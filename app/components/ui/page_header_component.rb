# typed: true

module Ui
  # Encabezado de página: kanji y lectura arriba (en neutro), título en sans y bajada opcional.
  #   render Ui::PageHeaderComponent.new(kanji: "計画", reading: "けいかく", title: "Plan de estudio")
  class PageHeaderComponent < ApplicationComponent
    def initialize(kanji:, reading:, title:, subtitle: nil)
      @kanji = kanji
      @reading = reading
      @title = title
      @subtitle = subtitle
    end
  end
end
