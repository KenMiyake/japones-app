# typed: false
# Sin RBI todavía: falta correr bin/tapioca dsl Minna::GrammarSection y pasarlo a typed: true.

module Minna
  # Gramática de la lección (§2): los puntos de gramática con sus ejemplos, tal como vienen
  # en la guía (Markdown). Se muestra como texto; editarla queda para más adelante.
  class GrammarSection < ApplicationRecord
    include Sectionable

    # Bloques de texto separados por líneas en blanco, para pintarlos como párrafos.
    def paragraphs
      body.to_s.strip.split(/\n{2,}/).map(&:strip).reject(&:empty?)
    end
  end
end
