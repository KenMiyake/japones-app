# typed: false
# Sin RBI todavía: falta correr bin/tapioca dsl Minna::MapPoint y pasarlo a typed: true.

module Minna
  # Un punto del mapeo JLPT de la lección (§1): «N も», nivel N5, estado 🟡 y su nota.
  class MapPoint < ApplicationRecord
    STATUSES = %w[green yellow red].freeze

    belongs_to :map_section, class_name: "Minna::MapSection", inverse_of: :points

    validates :point, presence: true, uniqueness: { scope: :map_section_id }
    validates :status, inclusion: { in: STATUSES }, allow_nil: true
  end
end
