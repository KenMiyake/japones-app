# 4. Clases y módulos

## 4.1 Una clase

```ruby
class ReviewQueue
  NEW_PER_DAY = 5                           # constante de la clase

  attr_reader :now, :new_per_day            # crea los métodos now y new_per_day

  def initialize(now: Time.current, new_per_day: NEW_PER_DAY)   # el constructor
    @now = now                              # @variable: variable de instancia
    @new_per_day = new_per_day
  end

  def counts
    { due: due_cards.count, new: new_cards.count }
  end
end

queue = ReviewQueue.new(new_per_day: 3)    # new crea el objeto y llama a initialize
queue.new_per_day                           # => 3
```

- **Variables de instancia** (`@now`): cada objeto tiene las suyas. Son **siempre privadas**:
  desde fuera solo se ven a través de métodos.
- `attr_reader :now` escribe por ti `def now = @now`. `attr_writer` crea el *setter* `now=`,
  y `attr_accessor` crea los dos.
- `ReviewQueue::NEW_PER_DAY` lee la constante desde fuera.

## 4.2 `self` y los métodos de clase

`self` es «el objeto actual». Dentro de un método de instancia es el objeto, y en el cuerpo de
la clase es **la clase misma**.

```ruby
class PlanWeek
  def self.current(today = Date.current)    # método de CLASE: PlanWeek.current
    …
  end

  def current?(today = Date.current)        # método de INSTANCIA: semana.current?
    (starts_on..ends_on).cover?(today)
  end
end
```

Varios métodos de clase se agrupan con `class << self`:

```ruby
module PlanWeekSections
  class << self
    def register(key, partial:, position: 100) = …
    def all = …
  end
end
```

## 4.3 Herencia y `super`

```ruby
class ApplicationRecord < ActiveRecord::Base     # < : hereda
  primary_abstract_class
end

class PlanWeek < ApplicationRecord               # PlanWeek → ApplicationRecord → ActiveRecord::Base
  def reload(...)
    remove_instance_variable(:@next_starts_on) if defined?(@next_starts_on)   # algo propio…
    super                                        # …y llama al mismo método del padre
  end
end
```

`super` sin paréntesis pasa los mismos argumentos que recibió el método. Ruby solo tiene
**herencia simple** (un padre). Para compartir comportamiento entre clases no emparentadas
están los módulos.

## 4.4 Módulos: dos usos

Un módulo es como una clase que **no se puede instanciar**. Sirve para dos cosas.

### Uso 1: espacio de nombres

```ruby
module Srs
  class Card < ApplicationRecord; end       # Srs::Card
  class Scheduler; end                      # Srs::Scheduler
end
```

Evita choques de nombres y agrupa por dominio. **En esta app** cada pack tiene el suyo: `Srs`,
`Minna`, `KanjiStudy`. `core` no tiene namespace (`Lesson`, `PlanWeek`).

### Uso 2: *mixin*, para compartir métodos

```ruby
module Sectionable
  def lesson_title = lesson_section&.title
end

class KanjiSection
  include Sectionable          # los métodos del módulo pasan a las instancias
end

KanjiSection.new.lesson_title
```

| Palabra | Efecto |
|---|---|
| `include M` | Los métodos de `M` pasan a ser **de instancia** |
| `extend M` | Los métodos de `M` pasan a ser **de clase** (o de ese objeto) |
| `prepend M` | Como `include`, pero `M` va **antes** que la clase: puede envolver sus métodos con `super` |

Ruby trae *mixins* famosos: **`Comparable`** (defines `<=>` y obtienes `<`, `>`, `between?`…)
y **`Enumerable`** (defines `each` y obtienes `map`, `select`, `sort_by` y los demás del
capítulo 2).

## 4.5 La búsqueda de métodos

Cuando envías un mensaje, Ruby busca el método en una cadena fija, los **ancestros**:

```ruby
Minna::KanjiSection.ancestors
# => [Minna::KanjiSection, Minna::Sectionable, ApplicationRecord, …, ActiveRecord::Base, …, Object, Kernel, BasicObject]
```

```mermaid
flowchart TB
    O["kanji_section.lesson"] --> C["1. Minna::KanjiSection"]
    C -- "no está" --> M["2. Los módulos incluidos<br/>(el último incluido, primero)"]
    M -- "no está" --> P["3. La clase padre y sus módulos"]
    P -- "…" --> OB["Object → Kernel → BasicObject"]
    OB -- "no está en ninguno" --> MM["method_missing<br/>(por defecto: NoMethodError)"]
```

Saber esto resuelve muchas dudas al leer Rails: un método que «no está» en el modelo está en
un módulo, en `ApplicationRecord` o en Active Record. `Clase.instance_method(:nombre).owner`
dice dónde está.

## 4.6 Clases abiertas

En Ruby se puede **reabrir** una clase y añadirle métodos, incluso a las del lenguaje:

```ruby
class Integer
  def dias = self * 86_400
end
5.dias      # => 432000
```

Active Support lo hace a gran escala (`5.days`, `"kanji".pluralize`, `nil.blank?`). Es
potente, pero peligroso en código propio: un cambio global se llama ***monkey patch***.
**En esta app** no hay ninguno.

## 4.7 Objetos de valor: `Struct` y `Data`

Para agrupar unos pocos datos sin escribir una clase entera:

```ruby
Section = Data.define(:key, :partial, :position)       # Ruby 3.2: inmutable
s = Section.new(key: :kanji, partial: "…", position: 10)
s.position                  # => 10
s.with(position: 20)        # una copia con un valor distinto; s no cambia

Punto = Struct.new(:x, :y)  # más antiguo: mutable
```

**En esta app** `Data.define` se usa para valores que no cambian: `Book`,
`PlanWeekSections::Section`, `Minna::BookProgress::Item`, `NavigationHelper::NavItem`. Dos
objetos `Data` con los mismos valores son **iguales** (`==`): es un *Value Object*.

## 4.8 El objeto de servicio: una clase para un caso de uso

Un patrón habitual en Rails (no es del lenguaje): una clase con un solo método público que
hace **una cosa**:

```ruby
class PlanShift
  class Invalid < StandardError; end      # su propio error

  def self.call(...) = new(...).call

  def initialize(after:, days:)
    @after = after
    @days = days
  end

  def call
    validate_days!
    ApplicationRecord.transaction { … }
  end

  private

  def validate_days! = …
end
```

Ventajas: un nombre claro, los datos en el constructor y lo interno privado. Se prueba sin
controlador.

## Ejercicios

1. En `rails console`: `Srs::Card.ancestors.first(8)`. ¿Dónde se mete `ApplicationRecord`?
2. `Srs::Card.instance_method(:save).owner`: ¿de qué módulo viene `save`?
3. Escribe una clase `Contador` que incluya `Comparable` y defina `<=>`, y prueba `sort` y
   `max` con varios.
4. Escribe con `Data.define` un valor `Intervalo(desde, hasta)` con un método
   `dias = (hasta - desde).to_i`.

Siguiente: [5. Ruby idiomático y metaprogramación](05-ruby-idiomatico-y-meta.md).
