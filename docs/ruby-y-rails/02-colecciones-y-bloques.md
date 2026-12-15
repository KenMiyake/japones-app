# 2. Colecciones y bloques

Este capítulo es el más importante de la Parte I. Los **bloques** son la idea más
característica de Ruby, y casi todo Rails los usa: `each`, `transaction do`, `respond_to do`,
`routes.draw do`.

## 2.1 Arrays

```ruby
kanji = ["英", "新", "場"]
kanji[0]          # => "英"
kanji[-1]         # => "場" — los índices negativos cuentan desde el final
kanji.first(2)    # => ["英", "新"]
kanji << "地"     # añade al final (modifica el array)
kanji.include?("場")   # => true
kanji.size        # => 4
%w[read write]    # => ["read", "write"] — atajo para arrays de palabras
%i[index show]    # => [:index, :show]   — atajo para arrays de símbolos
```

`%w[]` y `%i[]` aparecen por todo el código de Rails: `only: %i[index show]`.

## 2.2 Hashes

Un hash asocia claves con valores (en otros lenguajes, diccionario o mapa):

```ruby
counts = { due: 7, new: 10 }        # claves símbolo: la forma moderna
counts[:due]                        # => 7
counts[:otra]                       # => nil (no existe)
counts.fetch(:otra)                 # KeyError: fetch exige que exista
counts.fetch(:otra, 0)              # => 0
counts[:hechas] = 3                 # añade
counts.keys                         # => [:due, :new, :hechas]
counts.sum { |_clave, valor| valor }    # => 20

{ "again" => 1, "hard" => 2 }       # claves String: con =>
```

**Atajo de Ruby 3.1:** si la variable se llama como la clave, se omite el valor:

```ruby
rating = "good"; reviewed_at = Time.current
{ rating:, reviewed_at: }           # => { rating: "good", reviewed_at: … }
```

**En esta app** se usa mucho: `card.reviews.create!(rating:, reviewed_at: now)` en
`Srs::Scheduler`.

## 2.3 Rangos

```ruby
(1..5).to_a        # => [1, 2, 3, 4, 5]  — incluye el final
(1...5).to_a       # => [1, 2, 3, 4]     — excluye el final
(1..25).include?(7)
(starts_on..ends_on).cover?(hoy)   # ¿hoy está dentro?
(..hoy)            # sin inicio: «hasta hoy»
```

**En esta app**, `Book::MINNA_I` guarda sus lecciones como `1..25`, y
`PlanWeek.where(starts_on: ..today)` se traduce en SQL a `starts_on <= hoy`.

## 2.4 Bloques: código que se pasa a un método

Un **bloque** es un trozo de código entre `do … end` o `{ … }` que se le entrega a un método.
El método decide cuándo y cuántas veces ejecutarlo.

```ruby
3.times { puts "hola" }            # el método times ejecuta el bloque 3 veces

["英", "新"].each do |kanji|       # |kanji| es el parámetro del bloque
  puts kanji
end
```

Por convención, `{ }` se usa en bloques de una línea y `do … end` en los de varias.

### Cómo recibe un método un bloque: `yield`

```ruby
def dos_veces
  yield        # ejecuta el bloque
  yield
end

dos_veces { puts "¡eco!" }

def con_cronometro
  inicio = Time.now
  resultado = yield              # ejecuta el bloque y recoge lo que devuelve
  puts "tardó #{Time.now - inicio} s"
  resultado
end

con_cronometro { Srs::ReviewQueue.new.counts }
```

Este patrón (**hacer algo antes y después del bloque**) es el de muchas APIs de Rails:

```ruby
Card.transaction do      # BEGIN … el bloque … COMMIT (o ROLLBACK si hay una excepción)
  card.reviews.create!(…)
  card.update!(…)
end

card.with_lock do        # SELECT … FOR UPDATE … el bloque … COMMIT
  …
end
```

Rails no necesita que escribas `BEGIN` y `COMMIT`: te da un método que envuelve tu bloque.

## 2.5 Enumerable: recorrer y transformar

Arrays, hashes, rangos y las consultas de Active Record comparten los métodos de
**Enumerable**:

| Método | Qué devuelve | Ejemplo |
|---|---|---|
| `each` | El mismo objeto (se usa por el efecto) | `kanji.each { |k| puts k }` |
| `map` | Un array con el resultado del bloque para cada uno | `cards.map { |c| c.card_type }` |
| `select` / `filter` | Los que cumplen | `weeks.select { |w| w.starts_on > after }` |
| `reject` | Los que no cumplen | `entries.reject(&:checked?)` |
| `find` | El primero que cumple, o `nil` | `steps.find { |s| s["key"] == "start" }` |
| `filter_map` | `map` y quita los `nil` | `characters.filter_map { |c| found[c] }` |
| `sum`, `count`, `min_by`, `max_by` | Agregados | `counts.values.sum` |
| `sort_by` | Ordenado por lo que devuelve el bloque | `sections.sort_by(&:position)` |
| `group_by` | Hash de grupos | `cards.group_by(&:state)` |
| `index_by` (Rails) | Hash por clave | `Kanji.where(…).index_by(&:character)` |
| `each_with_index` | Cada uno y su posición | `RATINGS.each_with_index { |r, i| … }` |
| `reduce` / `inject` | Acumula en un valor | `pares.map { … }.reduce(:or)` |
| `any?`, `all?`, `none?` | Booleano | `tabs.any? { |t| t.key == "tarjetas" }` |

```ruby
# Encadenar es lo natural:
Srs::Card.all.select(&:state_new?).map(&:reviewable).uniq.first(5)
```

**En esta app**, `Srs::ReviewQueue#new_cards` construye una consulta por cada par
(tipo, id) y las une con `reduce(:or)`: `a.or(b).or(c)…`.

### `&:metodo`: el atajo

```ruby
cards.map(&:card_type)            # igual que cards.map { |c| c.card_type }
```

`&` convierte el símbolo en un bloque que llama a ese método. Es de las cosas que más se ven
en código Ruby.

### `it`: el parámetro implícito (Ruby 3.4)

```ruby
cards.map { it.card_type }        # `it` es el único parámetro del bloque
```

## 2.6 Procs y lambdas: bloques guardados en una variable

Un bloque no es un objeto: viaja pegado a una llamada. Para **guardarlo** se convierte en un
`Proc` o en una lambda:

```ruby
doble = ->(x) { x * 2 }      # lambda (sintaxis «stabby»)
doble.call(4)                # => 8
doble.(4)                    # => 8, otra forma
[1, 2].map(&doble)           # => [2, 4] — & convierte la lambda en bloque
```

| | `lambda` / `->` | `Proc.new` / `proc` |
|---|---|---|
| Argumentos | Estrictos, como un método | Flexibles: faltan → `nil`, sobran → se ignoran |
| `return` | Sale de la lambda | Sale del **método que la contiene** |

En Rails, las lambdas aparecen donde algo se evalúa **más tarde**:

```ruby
scope :unseen, -> { where(state: "new") }                 # se evalúa en cada uso, no al cargar la clase
has_many :reviews, -> { order(:reviewed_at, :id) }        # el orden se aplica al consultar
validates :x, if: -> { plan_week.present? }               # la condición se mira al validar
```

Si `scope :unseen, where(state: "new")` se escribiera sin lambda, la consulta se construiría
**una vez al cargar la clase**. Con una condición que dependa de la hora, quedaría congelada.

## 2.7 Mutar o no mutar

```ruby
nombres = ["b", "a"]
nombres.sort      # => ["a", "b"] — devuelve uno nuevo; nombres sigue ["b", "a"]
nombres.sort!     # ordena EL MISMO array — el ! avisa: «cuidado, modifica»
CONST = %w[a b].freeze    # freeze: ya no se puede modificar
```

**En esta app** las constantes de listas se congelan
(`KANJI_CARD_TYPES = %w[read write].freeze`). Así nadie puede cambiarlas por error en
ejecución. Muchos archivos de Ruby empiezan con `# frozen_string_literal: true`, que congela
todos los textos literales del archivo.

## Ejercicios

1. Dado `counts = { due: 7, new: 10 }`, calcula el total de dos formas: con `values.sum` y con
   `sum { … }`.
2. Escribe un método `repetir(n)` que ejecute su bloque `n` veces y devuelva un array con los
   resultados. Pista: `yield` devuelve lo que devuelve el bloque.
3. En `rails console`: `KanjiStudy::Kanji.limit(10).map(&:character).join(" ")`.
4. ¿Por qué `scope :recientes, where("created_at > ?", 1.day.ago)` sería un error? (Pista: 2.6.)

Siguiente: [3. Métodos](03-metodos.md).
