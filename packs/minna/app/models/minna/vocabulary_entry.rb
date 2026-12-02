# typed: true

module Minna
  class VocabularyEntry < ApplicationRecord
    belongs_to :vocabulary_section, class_name: "Minna::VocabularySection", inverse_of: :entries
    belongs_to :word, class_name: "KanjiStudy::Word", optional: true

    enum :group, VocabularySection::GROUPS.index_by(&:itself), validate: true, prefix: true

    validates :term, presence: true, uniqueness: { scope: %i[vocabulary_section_id group] }
    validates :reading, format: { with: KanjiStudy::Word::KANA, message: :kana_only }, allow_blank: true

    normalizes :reading, :meaning_es, :note, with: ->(value) { value.strip.presence }

    # Busca o crea la palabra de kanji_study si ya hay lectura. No pisa una palabra que
    # existía: solo completa su significado y su lección si estaban vacíos. Al enlazarla le
    # crea su tarjeta Leer (KanjiStudy::CardSync.sync_word), que se estudia en la lección.
    def link_word!(lesson: nil)
      return word if word || reading.blank?

      found = KanjiStudy::Word.find_or_initialize_by(text: term, reading:)
      found.meaning_es ||= meaning_es
      found.lesson ||= lesson
      return unless found.save

      update!(word: found)
      KanjiStudy::CardSync.sync_word(found)
      found
    end
  end
end
