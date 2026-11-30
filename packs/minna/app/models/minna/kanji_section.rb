# typed: true

module Minna
  # Kanji curados de la lección (§4 de la guía). Cada entrada guarda lo que dice la guía y,
  # si el kanji existe en kanji_study, se enlaza con él (página, estado de repaso, sabido).
  class KanjiSection < ApplicationRecord
    include Sectionable

    has_many :entries, -> { order(:position, :id) }, class_name: "Minna::KanjiEntry",
                                                     inverse_of: :kanji_section, dependent: :destroy
  end
end
