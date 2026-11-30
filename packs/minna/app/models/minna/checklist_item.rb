# typed: true

module Minna
  class ChecklistItem < ApplicationRecord
    belongs_to :checklist_section, class_name: "Minna::ChecklistSection", inverse_of: :items

    validates :text, presence: true, uniqueness: { scope: :checklist_section_id }

    def checked?
      checked_at.present?
    end

    def check!(checked)
      update!(checked_at: checked ? (checked_at || Time.current) : nil)
    end
  end
end
