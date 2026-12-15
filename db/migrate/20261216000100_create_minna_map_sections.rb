# typed: true

# Mapa de la lección (§1 de la guía): qué cubre, qué deberías poder hacer al terminar y el
# mapeo JLPT, punto por punto, con su estado (🟢 / 🟡 / 🔴). Backlog 6a.
class CreateMinnaMapSections < ActiveRecord::Migration[8.1]
  def change
    create_table :minna_map_sections do |t|
      t.text :summary
      t.text :goals, array: true, null: false, default: []

      t.timestamps
    end

    create_table :minna_map_points do |t|
      t.references :map_section, null: false, foreign_key: { to_table: :minna_map_sections, on_delete: :cascade }
      t.text :point, null: false
      t.string :level
      t.string :status # green, yellow, red o nada
      t.text :note
      t.integer :position, null: false, default: 0

      t.timestamps
    end
    add_index :minna_map_points, [ :map_section_id, :point ], unique: true
  end
end
