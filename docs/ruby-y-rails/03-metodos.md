# 3. Métodos

## 3.1 Definir y llamar

```ruby
def saludo(nombre)
  "Hola, #{nombre}"      # la última expresión es lo que devuelve: sin return
end

saludo("Ken")            # => "Hola, Ken"
saludo "Ken"             # los paréntesis son opcionales
```

- **Retorno implícito.** Un método devuelve el valor de su última expresión. `return` solo
  se usa para salir antes.
- **Paréntesis opcionales.** Rails aprovecha esto para que el código parezca un lenguaje
  propio: `validates :character, presence: true` es la llamada
  `validates(:character, { presence: true })`.

## 3.2 Tipos de argumentos

```ruby
def ejemplo(a, b = 2, *resto, c:, d: 4, **opciones, &bloque)
end
```

| Tipo | Sintaxis | Al llamar |
|---|---|---|
| Posicional obligatorio | `a` | `ejemplo(1, …)` |
| Posicional con valor por defecto | `b = 2` | se puede omitir |
| Resto (*splat*) | `*resto` | recoge los posicionales que sobran en un array |
| Con nombre obligatorio | `c:` | `ejemplo(1, c: 3)` |
| Con nombre opcional | `d: 4` | se puede omitir |
| Resto con nombre (*double splat*) | `**opciones` | recoge los nombres que sobran en un hash |
| Bloque explícito | `&bloque` | el bloque, como `Proc` |

**Los argumentos con nombre** (*keyword arguments*) son lo habitual en código moderno porque
se leen solos:

```ruby
# En esta app:
Srs::ReviewQueue.new(now: Time.current, new_per_day: 5)
PlanShift.call(after: Date.current, days: 3)
Minna::LessonProgress.new(lesson, content: true)

def initialize(now: Time.current, new_per_day: NEW_PER_DAY, card_types: nil)
```

Los valores por defecto se **evalúan en cada llamada**: `now: Time.current` da la hora del
momento, no la de cuando se cargó la clase.

### Pasar argumentos de largo: `...`

```ruby
def self.call(...)       # recibe cualquier combinación de argumentos y bloque
  new(...).call          # y los pasa tal cual
end
```

**En esta app** es el patrón de los servicios (`PlanShift.call`, `Minna::CurrentLesson.call`):
el método de clase crea el objeto y lo ejecuta, y el que llama escribe una sola línea.

## 3.3 Las convenciones de nombre: `?`, `!` y `=`

Ruby permite tres signos al final del nombre de un método. No cambian nada en el lenguaje:
**son una promesa al lector**.

| Final | Promete | Ejemplos |
|---|---|---|
| `?` | Devuelve verdadero o falso (un **predicado**) | `empty?`, `done?`, `state_new?`, `content?` |
| `!` | Hace algo **peligroso o más drástico** que la versión sin `!`: modifica el objeto, o lanza una excepción en vez de devolver `false` | `sort!`, `save!`, `review!`, `undo!`, `find_by_code!` |
| `=` | Es un ***setter***: se llama con asignación | `on_readings_text=(texto)` → `kanji.on_readings_text = "ショク"` |

En Rails, el `!` tiene un significado preciso: `save` devuelve `false` si no valida, y
`save!` lanza una excepción. **En esta app**, `Srs::Scheduler#review!` lleva `!` porque
escribe en la base y lanza si la respuesta no es válida.

## 3.4 Métodos de una línea

```ruby
def ends_on = next_starts_on ? next_starts_on - 1 : starts_on + 6   # «endless method», Ruby 3.0
def initialize(app) = @app = app
```

## 3.5 Cláusulas de guarda: salir pronto

En vez de anidar `if`, se descartan primero los casos raros:

```ruby
def create
  card = Card.find(params.expect(:card_id))
  rating = params.expect(:rating)
  return head :unprocessable_content unless Scheduler::RATINGS.key?(rating)   # guarda

  Scheduler.new.review!(card, rating)
  redirect_to return_path, status: :see_other
end
```

El caso normal queda abajo, sin sangría.

## 3.6 Memorizar: calcular una vez

```ruby
def checklist
  @checklist ||= begin               # begin … end agrupa varias líneas en una expresión
    items = ChecklistItem.where(…)
    [items.where.not(checked_at: nil).count, items.count]
  end
end
```

`||=` no sirve si el valor puede ser `nil` o `false`, porque lo volvería a calcular cada vez.
Para eso:

```ruby
def done?
  return @done if defined?(@done)    # defined? distingue «nunca asignado» de «asignado a false»
  @done = …
end
```

**En esta app** las dos formas están en `Minna::LessonProgress`.

## 3.7 Visibilidad: `public`, `private` y `protected`

```ruby
class ReviewQueue
  def counts                # público: la interfaz
    { due: due_cards.count, new: new_cards.count }
  end

  private                   # lo que sigue es interno

  def introduced_today_pairs
    …
  end
end
```

- **`private`**: solo se puede llamar desde dentro del objeto, sin receptor explícito.
- **`protected`**: también desde otros objetos de la misma clase. Se usa poco.

La regla es la del encapsulamiento (*information hiding*, Parnas 1972; ver
[Por dentro, capítulo 5](../por-dentro/05-arquitectura-y-teoria.md#54-modularidad-por-qué-hay-packs)):
la interfaz pública es pequeña, y lo interno se puede cambiar sin romper a nadie.

## 3.8 Excepciones: lo básico

```ruby
def parse(fecha)
  Date.iso8601(fecha)
rescue Date::Error           # un método entero puede tener su rescue, sin begin
  nil
end

raise ArgumentError, "respuesta desconocida: #{rating.inspect}"
```

El [capítulo 5](05-ruby-idiomatico-y-meta.md#53-excepciones) lo amplía.

## Ejercicios

1. Escribe `pluralizar(n, singular, plural: singular + "s")` que devuelva `"1 tarjeta"` o
   `"3 tarjetas"`. Pruébalo con `pluralizar(2, "lección", plural: "lecciones")`.
2. ¿Por qué `Minna::LessonProgress#done?` no podría memorizarse con `@done ||= …`?
3. Busca en el código tres métodos con `!` y explica qué tiene de «peligroso» cada uno.
4. Reescribe un `if` anidado de tu trabajo con cláusulas de guarda.

Siguiente: [4. Clases y módulos](04-clases-y-modulos.md).
