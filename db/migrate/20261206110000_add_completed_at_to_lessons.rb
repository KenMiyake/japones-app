# typed: true

# Una lección se puede dar por hecha a mano (además de la regla automática: checklist
# completo y tarjetas vistas). Ver docs/fichas/0009-inicio-y-leccion-como-unidad.md.
class AddCompletedAtToLessons < ActiveRecord::Migration[8.1]
  def change
    add_column :lessons, :completed_at, :datetime
  end
end
