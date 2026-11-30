# typed: true

module Minna
  class KanjiEntry < ApplicationRecord
    belongs_to :kanji_section, class_name: "Minna::KanjiSection", inverse_of: :entries
    belongs_to :kanji, class_name: "KanjiStudy::Kanji", optional: true

    validates :character, presence: true, uniqueness: { scope: :kanji_section_id }
  end
end
