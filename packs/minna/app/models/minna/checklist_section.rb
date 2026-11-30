# typed: true

module Minna
  # Checklist de la lección (§12): casillas que se marcan y quedan guardadas.
  class ChecklistSection < ApplicationRecord
    include Sectionable

    has_many :items, -> { order(:position, :id) }, class_name: "Minna::ChecklistItem",
                                                   inverse_of: :checklist_section, dependent: :destroy

    def checked_count
      items.count(&:checked?)
    end
  end
end
