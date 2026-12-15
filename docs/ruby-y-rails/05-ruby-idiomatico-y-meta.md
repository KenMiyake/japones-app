# 5. Ruby idiomático y metaprogramación

Con lo visto hasta aquí ya se puede escribir Ruby. Este capítulo enseña a escribirlo **como
lo escribe la comunidad**. Sobre todo, enseña a **entender cómo Rails crea su «magia»**: no
es magia, es metaprogramación con las herramientas de los capítulos 2 a 4.

## 5.1 *Duck typing*

> «Si camina como un pato y grazna como un pato, es un pato.»

En Ruby no se pregunta **qué es** un objeto, sino **qué sabe hacer**:

```ruby
def mostrar(algo)
  algo.to_s.upcase          # vale cualquier cosa que entienda to_s
end
```

**En esta app**, `render tab.content` funciona igual con una sección de kanji, de vocabulario o
de checklist: a Rails solo le importa que el objeto sepa decir qué partial le toca
(`to_partial_path`). Una tarjeta de `srs` acepta como `reviewable` un kanji, una palabra o una
familia: cualquier modelo sirve.

Por la misma razón Ruby no tiene «interfaces» declaradas. Sorbet, en esta app, añade tipos
donde ayudan ([5.7](#57-tipos-graduales-con-sorbet)).

## 5.2 Convenciones de estilo

| Convención | Ejemplo |
|---|---|
| `snake_case` para métodos, variables y archivos | `review_queue.rb`, `new_per_day` |
| `CamelCase` para clases y módulos | `ReviewQueue`, `KanjiStudy` |
| `SCREAMING_SNAKE_CASE` para constantes | `NEW_PER_DAY` |
| Dos espacios de sangría, sin tabuladores | — |
| Predicados con `?`, peligrosos con `!` | `done?`, `save!` |
| Comillas dobles por defecto (estilo Rails omakase) | `"texto"` |
| Sin `return` final, sin `then`, sin `;` | — |
| `unless` solo sin `else` | `return unless valid?` |

**En esta app** RuboCop (`rubocop-rails-omakase`) comprueba el estilo en el CI. Por eso no se
discute en las revisiones.

## 5.3 Excepciones

```ruby
class PlanShift
  class Invalid < StandardError; end          # una excepción propia: hereda de StandardError
end

begin
  PlanShift.call(after:, days:)
rescue PlanShift::Invalid => e                # atrapa solo esa clase (y sus hijas)
  flash[:alert] = e.message
rescue Date::Error
  flash[:alert] = "Fecha inválida"
else
  # si no hubo excepción
ensure
  # siempre, haya o no excepción (cerrar archivos, soltar recursos)
end
```

- **Atrapa siempre algo concreto.** `rescue => e` atrapa todo `StandardError` y puede
  esconder errores de verdad.
- **Excepciones para lo excepcional.** Lo esperable («no hay repasos para deshacer») se
  modela con valores de retorno (`undo!` devuelve `nil`). Lo que no debería pasar (una
  respuesta desconocida) se modela con `raise`.
- `retry` dentro de `rescue` vuelve a intentar el `begin`.

## 5.4 *Pattern matching*

Desde Ruby 3.0, `case … in` compara **estructuras**, no solo valores:

```ruby
case respuesta
in { status: 200, body: }               # extrae body si status es 200
  procesar(body)
in { status: 404 | 410 }
  "no existe"
in { status: 500.. }
  reintentar
end

config => { tours: { general: { steps: } } }   # desestructura o lanza error si no encaja
```

Es útil con datos que vienen de fuera, como JSON o YAML. En el código de Rails típico se ve
poco.

## 5.5 Metaprogramación: código que escribe código

La **metaprogramación** es escribir código que crea o cambia código mientras el programa
corre. Ruby lo permite porque las clases son objetos (capítulo 1) que siguen abiertos
(capítulo 4).

### `send`: llamar a un método por su nombre

```ruby
kanji.send(:meaning_es)               # igual que kanji.meaning_es
campo = :meaning_es
kanji.public_send(campo)              # public_send respeta private
```

Sirve cuando el nombre del método llega como dato, por ejemplo desde un parámetro. Hay que
validar ese dato contra una lista cerrada antes de usarlo: si no, alguien podría llamar a
cualquier método. **En esta app**, `PendingQuery` hace eso con el filtro «lo que falta»
(`presence_in(Kanji::MISSING_FIELDS)`) antes de pasárselo al scope `Kanji.missing(campo)`.

### `define_method`: crear métodos en bucle

```ruby
class Card
  STATES = %w[new learning review relearning]

  STATES.each do |state|
    define_method("state_#{state}?") { self.state == state }
  end
end

card.state_new?        # existe aunque nadie escribió «def state_new?»
```

Así nacen muchos métodos de Rails. **En esta app**, `Srs::Card` declara
`enum :state, { new: "new", … }`, y `enum` crea `state_new?`, `state_review!` y los
scopes `Card.state_new`.

### Las «macros» de clase: el secreto de `has_many`

En el cuerpo de una clase, `self` **es la clase** (capítulo 4). Así que una línea como esta…

```ruby
class Srs::Card < ApplicationRecord
  has_many :reviews
  validates :card_type, presence: true
end
```

…es **una llamada a un método de clase** al cargar el archivo: `self.has_many(:reviews)`.
Ese método, heredado de `ActiveRecord::Base`, usa `define_method` para crear `reviews`,
`reviews=`, `reviews.build`… Veamos una versión de juguete:

```ruby
module MiniRecord
  def mi_has_many(nombre)                             # un método de CLASE (se usará con extend)
    define_method(nombre) do                          # crea un método de INSTANCIA
      clase = Object.const_get(nombre.to_s.chomp("s").capitalize)
      clase.where("#{self.class.name.downcase}_id" => id)
    end
  end
end

class Leccion
  extend MiniRecord
  mi_has_many :kanjis        # al cargar la clase, crea Leccion#kanjis
end
```

Con esto, `has_many`, `belongs_to`, `validates`, `scope`, `before_action`, `attr_reader` y
`delegate` dejan de ser palabras mágicas: son **métodos de clase que se ejecutan una vez al
cargar el archivo y que definen métodos o registran callbacks**.

### `method_missing`: responder a mensajes que no existen

```ruby
class Config
  def initialize(hash) = @hash = hash
  def method_missing(nombre, *args)
    @hash.key?(nombre) ? @hash[nombre] : super       # super: NoMethodError normal
  end
  def respond_to_missing?(nombre, incluir_privados = false) = @hash.key?(nombre) || super
end

Config.new(tema: "washi").tema     # => "washi"
```

Rails lo usaba antes para los *finders* dinámicos (`find_by_character("食")`). Hoy se prefiere
`define_method`, que deja métodos de verdad, más rápidos y que aparecen en `methods`.

### `instance_eval` y los DSL

Un **DSL** (lenguaje específico de dominio) es una API que se lee como un pequeño lenguaje.
Ruby los permite gracias a los bloques y a `instance_eval`, que **ejecuta un bloque con otro
`self`**:

```ruby
class Rutas
  def initialize = @rutas = []
  def get(ruta, to:) = @rutas << [:get, ruta, to]
  def self.draw(&bloque)
    rutas = new
    rutas.instance_eval(&bloque)       # dentro del bloque, self es `rutas`
    rutas
  end
end

Rutas.draw do
  get "/review", to: "reviews#show"    # get sin receptor → self.get → rutas.get
end
```

Así funcionan `Rails.application.routes.draw do … end`, los bloques de las migraciones
(`create_table do |t| … end`), los de las rutas de cada pack y muchos más.

```mermaid
flowchart LR
    A["Bloques (cap. 2)"] --> DSL["DSL de Rails:<br/>routes.draw, create_table,<br/>respond_to, configure"]
    B["self en el cuerpo de la clase (cap. 4)"] --> MAC["Macros de clase:<br/>has_many, validates,<br/>scope, before_action"]
    C["define_method, send (cap. 5)"] --> MAC
    D["Clases abiertas (cap. 4)"] --> AS["Active Support:<br/>5.days, blank?, pluralize"]
    E["Zeitwerk: nombre ↔ archivo"] --> AUTO["Clases sin require"]
```

## 5.6 Cuándo no usar metaprogramación

La metaprogramación hace el código **más corto y más difícil de seguir**: un método creado con
`define_method` no aparece al buscar `def state_new?`. Regla de esta app: **la usa Rails y la
usamos poco**. El código propio prefiere métodos escritos de forma explícita, aunque sean más
líneas, porque se encuentran con `grep` y Sorbet los entiende.

## 5.7 Tipos graduales con Sorbet

Ruby es dinámico, pero esta app usa **Sorbet** para comprobar tipos antes de ejecutar
([ADR 0007](../decisions/0007-sorbet-y-ci-en-github.md)):

```ruby
# typed: true          ← nivel de comprobación del archivo: false, true, strict…

# Lo que usa hoy esta app (PlanShiftsController):
days = T.let(Integer(texto, 10, exception: false), T.nilable(Integer))   # «days es Integer o nil»
T.must(days)                                                             # «aquí ya no es nil»

# El paso siguiente, que la app aún no usa: firmas por método
extend T::Sig
sig { params(after: Date, days: Integer).returns(T::Array[PlanWeek]) }
def call(after:, days:) = …
```

- `# typed: true` hace que Sorbet compruebe las llamadas: que el método exista y que el
  número de argumentos sea el correcto. Sin firmas, ya atrapa muchos errores.
- `T.let(valor, Tipo)` declara el tipo de una variable. `T.nilable(Integer)` significa
  «Integer o nil».
- `T.must(x)` dice «sé que aquí x no es nil». Si se equivoca, lanza un error al ejecutar.
- `sig` declara los tipos de los argumentos y del resultado de un método. Con firmas, Sorbet
  comprueba también los tipos, no solo que el método exista.
- Como Sorbet no entiende la metaprogramación de Rails, **Tapioca** genera archivos `.rbi` que
  le describen los métodos creados (`sorbet/rbi/dsl/`).

## Ejercicios

1. Amplía la `MiniRecord` de 5.5 con `mi_belongs_to :leccion`, que cree el método `leccion`.
2. Escribe un DSL `Menu.draw { item "Repaso", "/review" }` con `instance_eval`.
3. En `rails console`: `Srs::Card.instance_method(:reviews).source_location`. ¿Dónde está el
   método que creó `has_many`?
4. Busca un `rescue` en el código y comprueba que atrape una excepción concreta.

Siguiente: [6. La filosofía y las convenciones de Rails](06-convenciones-de-rails.md).
