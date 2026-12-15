# 1. Objetos y valores

## 1.1 Qué es Ruby

Ruby es un lenguaje **interpretado, dinámico y orientado a objetos**, creado por Yukihiro
«Matz» Matsumoto en Japón y publicado en 1995. Matz lo diseñó para la **felicidad del
programador**: que el código se lea casi como prosa. Toma ideas de Smalltalk (todo es un
objeto, los mensajes), de Perl (expresiones regulares, comodidad con el texto) y de Lisp
(bloques, el código como datos).

| Rasgo | Qué significa | Consecuencia |
|---|---|---|
| Interpretado | Se ejecuta sin un paso de compilación previo | Escribes y pruebas al momento, en la consola |
| Dinámico | Los tipos se comprueban al ejecutar, no antes | Flexible, pero los errores de tipo salen al ejecutar (esta app añade Sorbet para atrapar parte antes) |
| Orientado a objetos «puro» | **Todo** es un objeto: números, `nil`, clases | Todo responde a métodos: `5.times`, `nil.to_a` |

## 1.2 La consola

```sh
docker compose run --rm web irb
```

```ruby
irb> 1 + 2
=> 3
irb> "hola".upcase
=> "HOLA"
```

- `puts x` escribe `x` como texto y devuelve `nil`.
- `p x` escribe `x` como lo vería un programador (`"hola"` con comillas) y devuelve `x`. Es
  útil para depurar.
- Lo que sigue a `#` es un comentario.

## 1.3 Todo es un objeto, y todo es enviar mensajes

```ruby
5.class          # => Integer
5.even?          # => false
5.+(3)           # => 8   — el + es un método. `5 + 3` es azúcar para esto
nil.class        # => NilClass
Integer.class    # => Class — las clases también son objetos
```

`objeto.metodo` se lee como **«enviar el mensaje `metodo` al objeto»**. Es la idea de
Smalltalk: no se llama a una función, se le pide algo a un objeto y él decide cómo
responder. `5.respond_to?(:even?)` pregunta si entiende un mensaje.

## 1.4 Variables

```ruby
kanji = "食"          # variable local: minúsculas y snake_case
MAX_DAYS = 365        # constante: MAYÚSCULAS (Ruby avisa si se reasigna)
@kanji                # variable de instancia (capítulo 4)
$stdout               # variable global (casi nunca se usan)
```

- No se declara el tipo: la variable es una **etiqueta** que apunta a un objeto, y puede
  apuntar luego a otro de otro tipo.
- Los nombres van en **snake_case**: `review_queue`, `new_per_day`. Es la primera de muchas
  convenciones (capítulo 6).

## 1.5 Números

```ruby
7 / 2           # => 3     — entre enteros, división entera
7 / 2.0         # => 3.5
7 % 3           # => 1     — resto
2 ** 10         # => 1024
1_000_000       # => 1000000 — los _ solo ayudan a leer
3.7.round       # => 4
10.clamp(1, 5)  # => 5
```

**En esta app**, `KanjiStudy::CardSync` reparte en 7 días los repasos de los kanji sabidos con
`1 + rank % 7`. El `%` da un
número del 0 al 6 que depende de la posición del kanji.

## 1.6 Textos (String)

```ruby
nombre = "Ken"
"Hola, #{nombre}"        # => "Hola, Ken" — interpolación: solo con comillas dobles
'Hola, #{nombre}'        # => "Hola, \#{nombre}" — con simples, literal
"食べる".length          # => 3 — cuenta caracteres, no bytes (UTF-8)
"ショク、ジキ".split("、") # => ["ショク", "ジキ"]
"  hola ".strip          # => "hola"
"hola" + " " + "mundo"   # concatenar
"ja" * 3                 # => "jajaja"
"L%02d" % 7              # => "L07" — formato (así se escriben los códigos de lección)
```

**En esta app**, las lecturas se escriben en el formulario como texto (`ショク、ジキ`) y el
modelo las separa con `split`.

### Heredocs: textos largos

```ruby
mensaje = <<~TEXTO
  Plan desplazado.
  S3 y siguientes.
TEXTO
# <<~ quita la sangría común
```

## 1.7 Símbolos

```ruby
:good            # un símbolo
:good.class      # => Symbol
:good == :good   # => true, y además son el MISMO objeto
"good".to_sym    # => :good
```

Un símbolo es un **nombre**: inmutable y único. Se usa donde importa la identidad y no el
texto: claves de hash, nombres de métodos, opciones.

```ruby
validates :character, presence: true    # :character es el nombre del atributo
redirect_to review_path, status: :see_other
```

Regla práctica: si es un **identificador** (un estado, una opción, una clave), símbolo. Si es
**texto** que se muestra o se procesa, String.

## 1.8 `nil`, `true` y `false`: qué es verdadero

```ruby
nil           # «no hay nada». Es un objeto, de la clase NilClass
nil.to_a      # => []
nil.to_s      # => ""
```

**En Ruby solo `nil` y `false` son falsos. Todo lo demás es verdadero**, también `0`, `""` y
`[]`.

```ruby
if 0 then "verdadero" end      # => "verdadero"  (en JavaScript o PHP sería falso)
if "" then "verdadero" end     # => "verdadero"
```

Esto explica dos idiomas muy comunes:

```ruby
@cuenta ||= calcular        # si @cuenta es nil o false, calcula y guarda (memorización)
nombre = params[:name] || "Sin título"     # un valor por defecto
```

**En esta app**, `@missing ||= begin … end` en `LessonProgress` calcula lo que le falta a una
lección una sola vez por objeto.

Rails añade `blank?` y `present?`, que sí tratan `""`, `"  "` y `[]` como vacíos (capítulo 7).

## 1.9 Comparar y combinar

```ruby
1 == 1.0          # => true  — mismo valor
1.eql?(1.0)       # => false — mismo valor y tipo
a.equal?(b)       # mismo objeto exacto
1 <=> 2           # => -1   — «nave espacial»: -1, 0 o 1, base de sort
true && false     # => false
true || false     # => true
!true             # => false
x = valor_o_nil&.length   # «navegación segura»: si es nil, no llama y devuelve nil
```

`&&` y `||` **devuelven uno de los operandos**, no solo `true` o `false`:
`nil || "defecto"` devuelve `"defecto"`.

## 1.10 Condicionales

```ruby
if pendientes.zero?
  "Repaso de hoy al día"
elsif pendientes == 1
  "1 tarjeta"
else
  "#{pendientes} tarjetas"
end

"al día" unless pendientes.positive?            # unless = if not
return head(:unprocessable_content) unless valido   # condición al final: muy idiomático

estado = done ? "hecha" : "pendiente"          # ternario

case rating                                     # case compara con ===
when "again" then 1
when "hard", "good" then 2
else 0
end
```

**`if` es una expresión: devuelve un valor.** Se puede escribir `texto = if … else … end`.
**En esta app** la vista del Inicio elige así el texto del repaso.

## Ejercicios

1. En `irb`, ¿qué devuelve `"漢字".length`? ¿Y `"漢字".bytesize`? ¿Por qué son distintos?
2. ¿Qué imprime `puts(nil || 0 || "x")`? ¿Y `puts(false && "nunca")`?
3. Escribe una expresión que, dado `n`, devuelva `"1 tarjeta"` o `"n tarjetas"`.
4. Con `"L%02d"`, escribe el código de la lección 13.

Siguiente: [2. Colecciones y bloques](02-colecciones-y-bloques.md).
