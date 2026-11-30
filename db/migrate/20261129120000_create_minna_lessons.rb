# typed: true

class CreateMinnaLessons < ActiveRecord::Migration[8.1]
  def change
    # Secciones de una lección de Minna (pack minna). Cada sección apunta a su contenido con
    # delegated_type (sectionable), así que un tipo nuevo es una tabla nueva. Ver ADR 0005.
    create_table :minna_lesson_sections do |t|
      t.references :lesson, null: false, foreign_key: { on_delete: :cascade }
      t.string :key, null: false        # identifica la sección dentro de la lección: "kanji"
      t.string :title, null: false
      t.integer :position, null: false, default: 0
      t.references :sectionable, polymorphic: true, null: false, index: { unique: true }

      t.timestamps
    end
    add_index :minna_lesson_sections, [ :lesson_id, :key ], unique: true

    # --- Kanji (§4 de la guía) ---
    create_table :minna_kanji_sections, &:timestamps

    create_table :minna_kanji_entries do |t|
      t.references :kanji_section, null: false, foreign_key: { to_table: :minna_kanji_sections, on_delete: :cascade }
      t.references :kanji, foreign_key: { on_delete: :nullify } # el kanji de kanji_study, si existe
      t.string :character, null: false
      t.string :meaning_es
      t.string :on_text
      t.string :kun_text
      t.text :compounds
      t.text :why_now
      t.string :priority
      t.string :jlpt
      t.integer :position, null: false, default: 0

      t.timestamps
    end
    add_index :minna_kanji_entries, [ :kanji_section_id, :character ], unique: true

    # --- Vocabulario (§5 verbos y §6 alta frecuencia) ---
    create_table :minna_vocabulary_sections, &:timestamps

    create_table :minna_vocabulary_entries do |t|
      t.references :vocabulary_section, null: false,
                                        foreign_key: { to_table: :minna_vocabulary_sections, on_delete: :cascade }
      t.references :word, foreign_key: { on_delete: :nullify } # la palabra de kanji_study, si tiene lectura
      t.string :group, null: false       # verbs / high_frequency
      t.string :term, null: false        # tal como se escribe, sin furigana: お土産
      t.string :reading                  # en kana; vacía si no se pudo deducir
      t.string :meaning_es
      t.text :note
      t.integer :position, null: false, default: 0

      t.timestamps
    end
    add_index :minna_vocabulary_entries, [ :vocabulary_section_id, :group, :term ], unique: true

    # --- Checklist (§12) ---
    create_table :minna_checklist_sections, &:timestamps

    create_table :minna_checklist_items do |t|
      t.references :checklist_section, null: false,
                                       foreign_key: { to_table: :minna_checklist_sections, on_delete: :cascade }
      t.string :group                    # subtítulo de la guía: "Reconocimiento"
      t.text :text, null: false
      t.integer :position, null: false, default: 0
      t.datetime :checked_at

      t.timestamps
    end
    add_index :minna_checklist_items, [ :checklist_section_id, :text ], unique: true
  end
end
