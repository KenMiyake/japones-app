# typed: false

module Minna
  # Una sección de una lección (Kanji, Vocabulario, Checklist…). El contenido vive en su
  # propio modelo (sectionable) con delegated_type: agregar un tipo de sección es agregar
  # un modelo, su partial y su nombre a TYPES. Ver docs/decisions/0005.
  class LessonSection < ApplicationRecord
    TYPES = %w[Minna::KanjiSection Minna::VocabularySection Minna::ChecklistSection Minna::GrammarSection
               Minna::MapSection].freeze

    belongs_to :lesson
    delegated_type :sectionable, types: TYPES, dependent: :destroy

    validates :key, presence: true, uniqueness: { scope: :lesson_id }
    validates :title, presence: true

    scope :ordered, -> { order(:position, :id) }
    scope :of_lesson, ->(lesson) { where(lesson:) }

    # Lecciones que tienen alguna sección, en orden (una sola consulta, con subconsulta).
    def self.lessons_with_content
      ::Lesson.where(id: select(:lesson_id)).ordered.select(:id, :number, :title)
    end

    # Vuelve a pedir la sección de una lección, o la crea con su contenido vacío.
    def self.ensure!(lesson:, key:, title:, position:, type:)
      find_by(lesson:, key:) ||
        create!(lesson:, key:, title:, position:, sectionable: type.new)
    end
  end
end
