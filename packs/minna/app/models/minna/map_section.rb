# typed: false
# Sin RBI todavía: falta correr bin/tapioca dsl Minna::MapSection y pasarlo a typed: true.

module Minna
  # Mapa de la lección (§1): qué cubre, los objetivos y los puntos del mapeo JLPT con su
  # estado (🟢 dominado, 🟡 en progreso, 🔴 pendiente).
  class MapSection < ApplicationRecord
    include Sectionable

    has_many :points, -> { order(:position, :id) }, class_name: "Minna::MapPoint",
                                                    inverse_of: :map_section, dependent: :destroy

    # Cuántos puntos hay en cada estado: { "green" => 3, "yellow" => 4, "red" => 1 }.
    def status_counts
      MapPoint::STATUSES.index_with { |status| points.count { |point| point.status == status } }
    end
  end
end
