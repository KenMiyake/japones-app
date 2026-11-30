# typed: true

module Minna
  # Vocabulario útil de la lección: verbos a dominar (§5) y alta frecuencia (§6). No tiene
  # que ser el del libro: es el que conviene saber. Cada entrada con lectura se enlaza con
  # una KanjiStudy::Word, así que su avance vive en kanji_study.
  class VocabularySection < ApplicationRecord
    include Sectionable

    GROUPS = %w[verbs high_frequency].freeze

    has_many :entries, -> { order(:position, :id) }, class_name: "Minna::VocabularyEntry",
                                                     inverse_of: :vocabulary_section, dependent: :destroy

    # { "verbs" => [...], "high_frequency" => [...] }, en el orden de GROUPS.
    def entries_by_group
      grouped = entries.includes(word: :kanjis).group_by(&:group)
      GROUPS.filter_map { |group| [ group, grouped[group] ] if grouped[group] }.to_h
    end
  end
end
