# 7. Modelos: Active Record

Un modelo es una clase que representa una tabla. Este capítulo enseña a **usarlo**. Cómo
funciona por dentro (consultas perezosas, transacciones, bloqueos) está en
[Por dentro, capítulo 3](../por-dentro/03-datos.md).

## 7.1 Migraciones: crear y cambiar tablas

```ruby
# db/migrate/20261206110000_add_completed_at_to_lessons.rb
class AddCompletedAtToLessons < ActiveRecord::Migration[8.1]
  def change
    add_column :lessons, :completed_at, :datetime
  end
end
```

```ruby
create_table :plan_weeks do |t|           # un DSL con bloque (capítulo 5)
  t.string :code, null: false
  t.date :starts_on, null: false
  t.integer :first_lesson, null: false
  t.boolean :provisional, default: false, null: false
  t.timestamps                            # created_at y updated_at
  t.index :code, unique: true
  t.check_constraint "last_lesson >= first_lesson"
end
add_reference :kanjis, :plan_week, foreign_key: { on_delete: :nullify }   # columna plan_week_id + FK
```

- Una migración **nunca se edita** después de aplicarse en otra base: se escribe otra nueva.
- `bin/rails db:migrate` las aplica y actualiza `db/schema.rb`, y `db:rollback` deshace la
  última.

## 7.2 Crear, leer, actualizar y borrar

```ruby
lesson = Lesson.new(number: 26)     # en memoria, sin guardar
lesson.save                         # INSERT → true, o false si no valida
lesson.save!                        # INSERT → o lanza ActiveRecord::RecordInvalid

Lesson.create!(number: 26)          # new + save!
Lesson.find(3)                      # por id → o ActiveRecord::RecordNotFound (404 en un controlador)
Lesson.find_by(number: 5)           # el primero que coincide → o nil
Lesson.find_by!(number: 5)          # → o RecordNotFound

lesson.update(title: "Kore wa")     # asigna y guarda → true/false
lesson.title = "…"; lesson.save     # lo mismo, en dos pasos
lesson.destroy                      # DELETE (con callbacks y dependent:)

Lesson.find_or_create_by!(number: 5)    # el patrón de los seeders: idempotente
```

## 7.3 Consultas

```ruby
Lesson.where(number: 1..7)                         # BETWEEN
Lesson.where(number: [1, 3, 5])                    # IN
Lesson.where.not(title: nil)
Lesson.where("number > ?", 10)                     # SQL con parámetro (?), nunca con #{}
PlanWeek.where(starts_on: ..Date.current)          # <=
Lesson.order(:number).limit(5).offset(5)
Lesson.pluck(:number)                              # => [1, 2, 3…] sin crear objetos
Lesson.count; Lesson.exists?(number: 5)
Srs::Card.group(:state).count                      # => { "new" => 500, "review" => 13 }
Srs::Card.where.missing(:reviews)                  # sin repasos (LEFT JOIN … IS NULL)
```

### Scopes: consultas con nombre

```ruby
class Srs::Card < ApplicationRecord
  scope :unseen, -> { where(state: "new") }
  scope :due, ->(now = Time.current) { where.not(state: "new").where(due_at: ..now) }
  scope :of_types, ->(types) { types ? where(card_type: Array(types).map(&:to_s)) : all }
end

Srs::Card.due(Time.current).of_types(:read).by_due     # se encadenan
```

Un scope es una lambda (capítulo 2) que devuelve una consulta. Siempre debe devolver una
`Relation`: por eso el `: all` del ejemplo, que significa «sin filtro».

## 7.4 Asociaciones

```ruby
class PlanWeek < ApplicationRecord; end

module KanjiStudy
  class Kanji < ApplicationRecord
    belongs_to :plan_week, optional: true                 # kanjis.plan_week_id
    has_many :readings, -> { order(:position, :id) },          # con un orden por defecto
             class_name: "KanjiStudy::KanjiReading", dependent: :destroy
    has_many :word_kanjis, class_name: "KanjiStudy::WordKanji", dependent: :destroy
    has_many :words, through: :word_kanjis                # muchos a muchos
    has_one :known_mark, class_name: "KanjiStudy::KnownKanji", dependent: :destroy
    has_many :srs_cards, as: :reviewable, class_name: "Srs::Card", dependent: :destroy   # polimórfica
  end
end
```

| Macro | La clave está en… | Crea, entre otros |
|---|---|---|
| `belongs_to :plan_week` | **esta** tabla (`plan_week_id`) | `kanji.plan_week`, `kanji.plan_week = semana` |
| `has_many :readings` | la **otra** tabla (`kanji_id`) | `kanji.readings`, `kanji.readings.create!`, `kanji.reading_ids` |
| `has_many :words, through:` | una tabla intermedia | `kanji.words` (con un JOIN) |
| `has_one :known_mark` | la otra tabla, como mucho una fila | `kanji.known_mark` |
| `belongs_to :reviewable, polymorphic: true` | `reviewable_type` + `reviewable_id` | `card.reviewable` (un kanji, una palabra…) |

- `dependent: :destroy` borra los hijos al borrar el padre.
- `belongs_to` es **obligatorio** por defecto. `optional: true` permite `nil`.
- `class_name:` hace falta cuando el nombre no basta para deducir la clase, por ejemplo con
  un namespace.

## 7.5 Validaciones

```ruby
validates :code, presence: true, uniqueness: true, format: { with: /\AS\d+\z/ }
validates :number, numericality: { only_integer: true, greater_than: 0 }
validates :practice_mode, inclusion: { in: %w[card paper pending] }
validate :lesson_range_is_ordered                 # una validación propia

private

def lesson_range_is_ordered
  return if first_lesson.nil? || last_lesson.nil?
  errors.add(:last_lesson, "no puede ser menor que la primera") if last_lesson < first_lesson
end
```

```ruby
semana.valid?            # corre las validaciones
semana.errors.full_messages   # => ["Code no puede estar en blanco"]
```

Recuerda que las validaciones protegen la experiencia del usuario y las restricciones de la
base protegen los datos ([Por dentro, 3.5](../por-dentro/03-datos.md#35-guardar-validaciones-callbacks-y-restricciones)).

## 7.6 Callbacks

```ruby
before_validation :apply_readings_text, if: -> { @readings_text }
after_save :sync_cards, if: :saved_change_to_plan_week_id?
after_create { CardSync.sync_kanji(kanji) }
after_destroy_commit :avisar        # después de confirmar la transacción
```

Orden al guardar: `before_validation` → validaciones → `before_save` → `before_create`/`update`
→ SQL → `after_create`/`update` → `after_save` → COMMIT → `after_commit`.

**Úsalos con cuidado**: lo que pasa en un callback no se ve al llamar a `save`. En esta app,
cada callback llama a un servicio con nombre (`CardSync`) y lleva un `if:` que dice cuándo
corre.

## 7.7 Enums

```ruby
enum :state, { new: "new", learning: "learning", review: "review", relearning: "relearning" },
     prefix: :state, validate: true

card.state_new?       # predicado
card.state_review!    # cambia y guarda
Srs::Card.state_new   # scope
```

Guardar el valor como texto (`"new"`), y no como número, hace la base legible y resistente a
reordenar la lista.

## 7.8 Concerns: compartir comportamiento entre modelos

```ruby
module Minna::Sectionable
  extend ActiveSupport::Concern

  included do                       # se ejecuta en el cuerpo de la clase que lo incluye
    has_one :lesson_section, as: :sectionable, class_name: "Minna::LessonSection", touch: true
    delegate :lesson, :title, :key, to: :lesson_section, allow_nil: true
  end
end

class Minna::KanjiSection < ApplicationRecord
  include Minna::Sectionable
end
```

Un *concern* es un *mixin* (capítulo 4) con dos comodidades: `included do` para llamar a
macros de clase, y `class_methods do` para añadir métodos de clase.

## 7.9 Active Support: el Ruby extendido de Rails

| Extensión | Ejemplo | Resultado |
|---|---|---|
| `blank?` y `present?` | `"".blank?`, `[].present?`, `"  ".blank?` | `true`, `false`, `true` |
| `presence` | `params[:q].presence \|\| "todo"` | el valor, o `nil` si está en blanco |
| `presence_in` | `params[:tab].presence_in(%w[kanji vocabulary])` | el valor si está en la lista, o `nil` |
| Tiempo | `3.days.from_now`, `1.week.ago`, `Time.current`, `Date.current` | En la zona de la app |
| Rangos de tiempo | `now.beginning_of_day..now.end_of_day` | «hoy» |
| Inflector | `"kanji".pluralize`, `"plan_week".camelize` | `"kanjis"`, `"PlanWeek"` |
| Colecciones | `index_by`, `index_with`, `many?`, `in_groups_of`, `excluding` | — |
| `delegate` | `delegate :lesson, to: :lesson_section` | `section.lesson` llama a `section.lesson_section.lesson` |
| `try` | `kanji.try(:lesson)` | Como `&.`, pero también si el método no existe |

**`Time.current`, no `Time.now`.** `Time.now` usa la zona del sistema operativo (en Docker,
UTC). `Time.current` usa `config.time_zone` (Santiago). Esta app siempre usa el segundo.

## Ejercicios

1. En `rails console`: ¿cuántas tarjetas hay en cada estado? (`group(:state).count`.)
2. Escribe una consulta con los kanji de la lección 5 que todavía no tienen mnemotecnia.
3. ¿Qué SQL genera `KanjiStudy::Kanji.joins(:words).distinct.count`? (Usa `.to_sql` sin el
   `count`.)
4. Lee `Srs::Card` entero y haz una lista de los métodos que crean sus macros (`has_many`,
   `enum`, `scope`).

Siguiente: [8. Rutas, controladores y vistas](08-rutas-controladores-vistas.md).
