# typed: true

module Minna
  # Lo común a todo contenido de sección: su LessonSection (y a través de ella, la lección).
  module Sectionable
    extend ActiveSupport::Concern

    included do
      has_one :lesson_section, as: :sectionable, class_name: "Minna::LessonSection", touch: true
      delegate :lesson, :title, :key, to: :lesson_section, allow_nil: true
    end
  end
end
