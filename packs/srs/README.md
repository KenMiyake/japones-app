# Pack `srs`

Motor de **repetición espaciada**: tarjetas, repasos, la cola diaria y el algoritmo FSRS.
Es genérico: no depende de ningún dominio. Decisión y alternativas en el
[ADR 0004](../../docs/decisions/0004-repaso-propio-con-fsrs.md).

> Estado: R1 (modelos y adaptador), R2 (cola diaria; las tarjetas de kanji las crea
> `kanji_study`) y R3 (pantalla de repaso en `/review`).

## Modelos

| Modelo | Tabla | Qué es |
|---|---|---|
| `Srs::Card` | `srs_cards` | Una tarjeta: algo repasable (`reviewable`, polimórfico) + un tipo (`card_type`, p. ej. `read`), con su estado FSRS y su `new_rank` (orden de entrada si es nueva). Una sola por repasable y tipo (`Srs::Card.for(kanji, :read)`). |
| `Srs::Review` | `srs_reviews` | Un repaso: la respuesta (`again`, `hard`, `good`, `easy`) y el estado de la tarjeta **antes** de responder. |

Estados de una tarjeta (`state`):

```
new ──Bien──▶ learning ──Bien──▶ review ──Otra vez──▶ relearning ──Bien──▶ review
       (pasos de minutos)          (días)              (pasos de minutos)
```

Scopes útiles: `Srs::Card.due(now)` (vistas y vencidas), `Srs::Card.unseen` (nuevas),
`Srs::Card.by_due`, `Srs::Card.by_new_rank`, `Srs::Card.of_types(:read)`,
`Srs::Review.since(fecha)`, `Srs::Review.lapses` (los "Otra vez").

Leeches (sanguijuelas, como en Anki; en kanji_study se muestran como "Difíciles"): `Srs::Card.leeches(now)` trae las tarjetas olvidadas 2 veces o más
(`lapses ≥ LEECH_LAPSES`) o con un "Otra vez" en los últimos 7 días
(`Srs::Review.recent_agains(now)`). No es un estado: se calcula del historial, así que
deshacer un repaso también lo deshace.

## El adaptador: `Srs::Scheduler`

Es el único código que conoce la gema `fsrs_ruby`.

```ruby
scheduler = Srs::Scheduler.new
card = Srs::Card.for(kanji, :read)

scheduler.preview(card)        # => { "again" => 1 min, "hard" => 6 min, "good" => 10 min, "easy" => +8 días }
scheduler.review!(card, :good) # guarda el repaso y actualiza la tarjeta
scheduler.undo!(card)          # deshace el último repaso
scheduler.retrievability(card) # probabilidad de recordarla ahora (0–1)

scheduler.mark_known!(card, due_at: 3.days.from_now) # nueva → en repaso, sin registrar repaso
scheduler.reset!(card)                               # vuelve a nueva
```

- **`mark_known!`** sirve para lo que ya se sabe (los kanji de "Sabidos"): toma la
  estabilidad y la dificultad de una respuesta "Fácil", pero con la fecha indicada, y **no**
  registra un repaso, porque no lo hubo. Solo afecta tarjetas nuevas.
- Parámetros por defecto en `Srs::Scheduler::DEFAULTS`: retención 90 %, pasos `1m 10m`,
  reaprendizaje `10m`, sin fuzz.

## La cola de hoy: `Srs::ReviewQueue`

```ruby
queue = Srs::ReviewQueue.new                 # new_per_day: 5 (Srs::ReviewQueue::NEW_PER_DAY)
queue.due_cards   # vencidas, la más atrasada primero
queue.new_cards   # nuevas de hoy, en orden de new_rank
queue.next_card   # la próxima: primero las vencidas, después las nuevas
queue.counts      # => { due: 0, new: 10 }
```

Reglas:

- **El cupo de nuevas cuenta repasables, no tarjetas.** Con 5, entran 5 kanji por día, cada
  uno con todas sus tarjetas (Leer y Escribir): son los bloques diarios del plan.
- **Un repasable empezado hoy no gasta otro cupo**: si ya viste la tarjeta Leer de 場, su
  tarjeta Escribir sigue en la cola y los cupos restantes se llenan con los siguientes.
- **El orden lo fija cada dominio** con `new_rank` (en kanji, el del plan). Las tarjetas sin
  `new_rank` nunca entran como nuevas ni gastan cupo: se introducen en otra página (p. ej. las
  palabras de una lección) y después vuelven solas como vencidas.
- **El día** va de medianoche a medianoche en la zona horaria de la app (Santiago).
- `card_types:` filtra por tipo (p. ej. solo `:read`).

- **Adelanto de aprendizaje:** cuando no queda nada vencido ni nuevo, `next_card` trae las
  tarjetas en aprendizaje que vencen en los próximos 20 minutos (`LEARN_AHEAD`), como Anki,
  para no cortar la sesión mientras esperan sus 10 minutos.
- `reviewed_today` cuenta los repasos de hoy (el progreso de la sesión).

## La pantalla de repaso

| Ruta | Qué hace |
|---|---|
| `GET /review` | La próxima tarjeta de la cola de hoy, con los contadores (vencidas, nuevas, hechas) y "Deshacer" el último repaso. Sin nada pendiente: "Listo por hoy" y cuándo vuelve la próxima. |
| `POST /review/answers` | Responde una tarjeta (`card_id`, `rating`) y vuelve a la sesión, o a `return_to` si es una ruta de esta app. |
| `POST /review/undo` | Deshace el último repaso (`Srs::Scheduler#undo!`). Con `review` (id firmado, lo pone `Srs::LastReviewComponent`) deshace ese repaso si sigue siendo el último de su tarjeta, y vuelve a `return_to`: así otra página (una lección) deshace solo lo suyo. Con dos pestañas, la lección deshace el repaso que ofreció aunque ya no sea el último de la lección (sí lo es de su tarjeta). |

**`Srs::ReviewCardComponent`** es la tarjeta: el anverso, "Mostrar respuesta" y, al girarla, el
reverso y las cuatro respuestas con el intervalo que daría cada una. Se puede usar en
cualquier página (`return_to:` para volver a ella, con su ancla). Teclado: **espacio** gira, **1–4**
responde (controlador de Stimulus `reveal`).

- `standalone: true` (solo /review): la tarjeta es lo único de la página. En el móvil la barra
  de acciones queda fija abajo y el teclado actúa en toda la ventana.
- Sin `standalone` (dentro de otra página, como una lección): barra en línea y la tarjeta es
  enfocable (tabindex); el teclado solo actúa con el foco dentro, así la barra espaciadora
  sigue desplazando la página. Las respuestas vuelven como un refresco de Turbo (visita
  `replace`): con `<% turbo_refreshes_with scroll: :preserve %>` en la página no se pierde
  la posición.

### Las caras de cada tarjeta: `Srs::CardFaces`

srs no sabe qué es un kanji. Cada dominio registra el componente que dibuja las caras de lo
que repasa, igual que `PlanWeekSections` en `core`:

```ruby
# packs/kanji_study/config/initializers/srs_card_faces.rb
Rails.application.config.to_prepare do
  Srs::CardFaces.register("KanjiStudy::Kanji", "KanjiStudy::KanjiCardFacesComponent")
end
```

El componente hereda de `Srs::CardFacesComponent`: recibe `card:` y `side:` (`:front` o
`:back`) y define `type_label(card)` ("Leer") y `short_label(card)` ("場"). Lo que no está
registrado se dibuja con el genérico.

## Probarlo en consola

```sh
docker compose run --rm web bin/rails console
```

```ruby
q = Srs::ReviewQueue.new
q.counts                                         # => {due: 0, new: 10}
q.new_cards.map { |c| [c.reviewable.character, c.card_type] }
# => [["英", "read"], ["英", "write"], ["新", "read"], …]

card = q.next_card
s = Srs::Scheduler.new
s.preview(card)
s.review!(card, :good)
card.reload.state       # => "learning"
card.reviews.last       # el repaso, con el estado previo
s.undo!(card)           # vuelve a "new"
```

## Por dentro

Cómo funciona `srs` por debajo de su API. Lo general de Rails está en la serie
[Por dentro](../../docs/por-dentro/README.md). El recorrido de un repaso, request a request,
está en el [README](../../README.md#cómo-funciona-por-dentro-un-día-de-estudio).

### El modelo de datos

```mermaid
erDiagram
    REVIEWABLE ||--o{ SRS_CARDS : "reviewable_type + reviewable_id"
    SRS_CARDS ||--o{ SRS_REVIEWS : "card_id (on_delete cascade)"
    SRS_CARDS {
        string reviewable_type "KanjiStudy::Kanji, KanjiStudy::Word…"
        bigint reviewable_id
        string card_type "read, write, distinguish"
        string state "new, learning, review, relearning (CHECK)"
        datetime due_at "cuándo vence"
        float stability "días hasta caer al 90 % de recuerdo"
        float difficulty "1–10"
        integer reps
        integer lapses "veces olvidada"
        integer new_rank "orden de entrada; null = fuera de la cola de nuevas"
    }
    SRS_REVIEWS {
        string rating "again, hard, good, easy"
        datetime reviewed_at
        string state "estado ANTES de responder"
        float stability "ídem"
        datetime due_at "ídem"
    }
```

Las garantías que da la base, aunque el código falle:

| Garantía | Cómo |
|---|---|
| Una tarjeta por repasable y tipo | Índice único `(reviewable_type, reviewable_id, card_type)`. `Card.for(kanji, :read)` hace `find_or_create_by` sobre él |
| Un estado válido | `CHECK state IN ('new','learning','review','relearning')` |
| Borrar una tarjeta borra su historial | `srs_reviews.card_id` con `on_delete: :cascade` |
| La cola es rápida | Índices en `due_at` (vencidas) y en `(state, new_rank)` (nuevas) |

La relación con lo que se repasa es **polimórfica**, así que no puede haber una clave foránea
hacia `kanjis` ni hacia `words`. Ese es el precio de que `srs` sea genérico
([capítulo 3](../../docs/por-dentro/03-datos.md#37-asociaciones-polimórficas-y-delegated_type)).
La limpieza la hace cada dominio: `has_many :srs_cards, as: :reviewable, dependent: :destroy`.

### Por qué cada repaso guarda el estado anterior

Un repaso no guarda solo la respuesta: guarda **cómo estaba la tarjeta antes**. Eso permite
dos cosas:

1. **Deshacer sin recalcular.** `undo!` le pasa ese estado a `fsrs.rollback` y la tarjeta
   vuelve exactamente a donde estaba. Es el patrón ***Memento*** (GoF): guardar una instantánea
   para poder volver a ella.
2. **Reconstruir la historia.** Con la secuencia de repasos se puede volver a simular una
   tarjeta, o recalibrar FSRS con otros parámetros.

### Datos que se calculan, no se guardan

| Dato | Cómo se obtiene | Por qué no es una columna |
|---|---|---|
| «Difícil» (*leech*) | `lapses >= 2` o un `again` en los últimos 7 días (`Card.leeches`) | Si fuera un estado, habría que mantenerlo al deshacer. Calculado, deshacer un repaso lo deshace solo |
| La cola de hoy | `ReviewQueue`, en cada request | Depende de la hora: lo que vence a las 15:00 no estaba vencido a las 14:59 |
| Los intervalos de los botones | `Scheduler#preview`, simulando las 4 respuestas sin guardar nada | Cambian con cada repaso |

La regla general es **una sola fuente de verdad**. Lo derivable se calcula, salvo que
calcularlo sea caro. Guardar un dato derivado obliga a mantenerlo sincronizado, y es fácil
equivocarse al hacerlo.

### El tiempo

- `due_at` y `reviewed_at` se guardan en **UTC**, como todo `datetime` en Rails.
- «Hoy» se calcula en la zona de la app: `now.beginning_of_day..now.end_of_day`, con
  `Time.current` en Santiago (`config.time_zone`). Así el cupo diario se reinicia a medianoche
  de Santiago, no de Greenwich.
- Todos los servicios aceptan `now:` (`ReviewQueue.new(now:)`, `review!(card, rating, now:)`).
  Los tests fijan el reloj (`travel_to`) o pasan una hora concreta. Una dependencia del reloj
  que se puede **inyectar** hace el código determinista y fácil de probar.

### Deshacer con seguridad: ids firmados y bloqueo

```mermaid
sequenceDiagram
    autonumber
    participant L as Lección (LastReviewComponent)
    participant C as ReviewUndosController
    participant S as Scheduler
    participant DB as PostgreSQL

    L->>L: review.signed_id(purpose: :undo, expires_in: …)
    Note over L: id firmado con secret_key_base:<br/>no se puede fabricar otro
    L->>C: POST /review/undo, review=«firmado», return_to=/lessons/L05
    C->>C: Review.find_signed(…, purpose: :undo)
    C->>S: undo!(card, review:)
    S->>DB: SELECT … FOR UPDATE (la tarjeta)
    S->>DB: ¿el último repaso de la tarjeta sigue siendo este?
    alt sí
        S->>DB: DELETE el repaso, UPDATE la tarjeta al estado previo
    else no (otra pestaña respondió después)
        S-->>C: nil → «No hay repasos para deshacer.»
    end
```

- **`signed_id`** firma el id con una clave del servidor (`MessageVerifier` y `secret_key_base`).
  Cambiar el número en el formulario no sirve: la firma no cuadraría. El `purpose` impide
  reutilizar un id firmado para otra cosa.
- **El bloqueo pesimista** (`with_lock`) serializa dos «Deshacer» simultáneos: el segundo
  espera y, al entrar, ve que ya no hay nada que deshacer.

### Por qué `Scheduler` es la única puerta a FSRS

FSRS (*Free Spaced Repetition Scheduler*) es el algoritmo moderno de Anki. Modela cada recuerdo
con **estabilidad** (cuánto aguanta) y **dificultad**, y programa el siguiente repaso para
cuando la probabilidad de recordar caiga al 90 % (`request_retention`). `Srs::Scheduler`
envuelve la gema `fsrs_ruby` (patrón **Adapter**):

- traduce `Srs::Card` al objeto de la gema y de vuelta (`to_fsrs`, `card_attributes`);
- fija los parámetros de la app (`DEFAULTS`);
- es el único archivo que nombra la gema (`FsrsRuby`) en todo el código.

Si mañana se cambia de gema, o se escribe el algoritmo a mano, solo cambia ese archivo
([ADR 0004](../../docs/decisions/0004-repaso-propio-con-fsrs.md)).

## Tests

`packs/srs/test/`: modelo, adaptador, cola, registro de caras, la tarjeta y la pantalla de repaso. Usan `Lesson` de `core` como "repasable" para no
depender de ningún dominio.
