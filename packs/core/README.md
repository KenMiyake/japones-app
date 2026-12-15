# Pack `core`

Lo que comparten todos los dominios: las **lecciones** de *Minna no Nihongo I* y las
**semanas del plan** de estudio. No depende de ningún otro pack (ver
[ADR 0001](../../docs/decisions/0001-packs-por-dominio.md)).

## Modelos

| Modelo | Tabla | Qué es |
|---|---|---|
| `Lesson` | `lessons` | Lección del libro (L01–L25). Es solo una referencia: el camino lo marcan las semanas. |
| `PlanWeek` | `plan_weeks` | Semana del plan (S1–S8): fecha de inicio, rango de lecciones y si es provisional. |

Reglas:

- `Lesson#number` es entero positivo y único. El título es opcional.
- `PlanWeek#code` tiene la forma `S<n>` y es único; `position` también es única.
- `last_lesson >= first_lesson` (validado en el modelo y con un check en la base de datos).
- Los rangos de lecciones pueden solaparse: L09 está en S4 y en S5.
- Cada semana guarda solo su inicio y dura hasta la víspera de la siguiente (la última, 7
  días): así una semana puede durar dos tras «Me atrasé». `PlanWeek.current` es la última
  semana que ya empezó, si no ha terminado, con la zona horaria de la app (Santiago).
- `PlanWeek#to_param` es el código, así que las URLs son `/plan_weeks/S3`.
- `Lesson#to_param` también es el código (`/lessons/L07`, pack `minna`); `Lesson.find_by_code!("L07")` la busca.

## Rutas y pantallas

| Ruta | Pantalla |
|---|---|
| `GET /plan_weeks` | Plan: una tarjeta por semana, con la actual y las provisionales marcadas. (El Inicio, `GET /`, está en `app/`: `HomeController`.) |
| `POST /plan_shift` | «Me atrasé o me adelanté N días»: corre las semanas desde una fecha (`PlanShift`) |
| `GET /plan_weeks/:code` | Semana: secciones de otros packs (kanji, distinguir) y sus lecciones, enlazadas a su página si algún pack la ofrece (`PlanWeeksHelper#lesson_page_path`; hoy, `minna`) |

## Punto de extensión: `PlanWeekSections`

La página de una semana muestra contenido de otros packs sin que `core` los conozca.
Cada pack registra un partial que recibe el local `plan_week`:

```ruby
# packs/<pack>/config/initializers/plan_week_sections.rb
Rails.application.config.to_prepare do
  PlanWeekSections.register(:mi_seccion, partial: "mi_pack/plan_weeks/section", position: 30)
end
```

- Se ordenan por `position` (menor primero). Registrar dos veces la misma clave la reemplaza.
- Va dentro de `to_prepare` porque en desarrollo el módulo se recarga y el registro se vacía.

Las claves foráneas de otros packs hacia `plan_weeks` y `lessons` usan
`on_delete: :nullify`: `core` puede borrar semanas o lecciones sin saber quién las usa.

## Datos iniciales

[`PlanSeeder`](app/services/plan_seeder.rb) lee `db/seeds/plan.csv` y crea L01–L25 y
S1–S8, desde el lunes 23/11/2026 (semana ISO 48) y en semanas consecutivas. Crea solo lo que falta (no
sobrescribe) y si el CSV trae un error no deja nada a medias.

## Por dentro

Cómo funciona `core` desde que arranca la app hasta que responde. Lo general de Rails está en
la serie [Por dentro](../../docs/por-dentro/README.md).

### Al arrancar

`core` no tiene initializers propios. Su papel en el arranque es **ofrecer un hueco** y que
otros packs lo llenen:

```mermaid
sequenceDiagram
    participant B as Arranque (to_prepare)
    participant KS as Initializer de kanji_study
    participant R as PlanWeekSections (core)

    B->>KS: to_prepare (al arrancar y tras cada recarga en desarrollo)
    KS->>R: register(:kanji, partial: …, position: 10)
    KS->>R: register(:confusable_groups, partial: …, position: 20)
    Note over R: @sections = { kanji: …, confusable_groups: … }
```

Es el patrón **Registry / Plugin** con **inversión de dependencias**: `core` define la
interfaz (un partial que recibe `plan_week`) y no importa ninguna clase de otro pack. Las
dependencias entre packs siguen yendo hacia `core`, nunca desde `core`
([capítulo 5](../../docs/por-dentro/05-arquitectura-y-teoria.md#54-modularidad-por-qué-hay-packs)).

### Una request: `GET /plan_weeks/S3`

```mermaid
sequenceDiagram
    autonumber
    participant C as PlanWeeksController (show)
    participant PW as PlanWeek
    participant R as PlanWeekSections
    participant V as plan_weeks/show
    participant P as Partials de otros packs

    C->>PW: find_by!(code: "S3")
    C->>V: render
    V->>R: all (ordenadas por position)
    R-->>V: [kanji, confusable_groups]
    loop cada sección
        V->>P: render partial, plan_week: @plan_week
    end
    V->>V: lecciones de la semana, con enlace si algún pack ofrece su página
```

### «¿Qué semana es hoy?»: el modelo de fechas

Una semana **no guarda su fin**: lo deduce del inicio de la siguiente.

```
S1  starts_on 15-11 ───────────────────── S2 starts_on 30-11 ── S3 starts_on 07-12 ──…
    └──── S1 dura 15 días (hasta 29-11) ──┘└── 7 días ─────────┘
```

- `PlanWeek.current(hoy)` = la última semana con `starts_on <= hoy`, si `hoy <= ends_on`.
- `ends_on` = `next_starts_on - 1`, y la última semana dura 7 días. Pedir `ends_on` semana a
  semana costaría una consulta por semana (N+1), así que `PlanWeek.ordered_with_ends` las carga
  todas y les pasa a cada una el inicio de la siguiente.
- Guardar solo un dato (el inicio) y deducir el otro evita que se contradigan: es
  **normalización**. Nunca puede haber un hueco ni un solape entre el fin de una semana y el
  inicio de la siguiente. Las validaciones `starts_between_neighbours` garantizan además el
  orden.

### Desplazar el plan: `PlanShift`

`POST /plan_shift` con «me atrasé 3 días desde el 01-12» corre 3 días el inicio de todas las
semanas que empiezan después de esa fecha:

```mermaid
sequenceDiagram
    autonumber
    participant C as PlanShiftsController
    participant S as PlanShift
    participant DB as PostgreSQL

    C->>C: valida fecha, dirección y días (rescue → aviso)
    C->>S: call(after: 01-12, days: +3)
    S->>DB: BEGIN
    S->>DB: SELECT … FROM plan_weeks ORDER BY position FOR UPDATE
    S->>S: ¿N entre ±365? ¿la semana en curso conserva al menos un día? ¿sigue el orden?
    S->>DB: UPDATE plan_weeks SET starts_on = starts_on + 3 (las siguientes)
    S->>DB: COMMIT
    C-->>C: 303 a /plan_weeks con «Plan desplazado +3 días: S3 y siguientes.»
```

- **Transacción con bloqueo** (`PlanWeek.ordered.lock`): las semanas se leen y se escriben sin
  que otra request las cambie en medio. Si algo no cuadra, `PlanShift::Invalid` deshace todo.
- Las semanas se mueven con **un solo `UPDATE`** (`update_all`), todas a la vez. Así se
  conserva su orden interno y solo hay que vigilar el borde con la semana anterior
  (`check_order!`). `update_all` **se salta las validaciones y los callbacks** de Active Record.
  Por eso `PlanShift` hace sus propias comprobaciones antes.
- Como cada semana dura hasta la víspera de la siguiente, mover los inicios **alarga o acorta
  sola** la semana en curso. No hay que tocar dos columnas.

### Las lecciones y los libros

- `Lesson` es una referencia del libro, con número, título y `completed_at` («marcada como
  hecha»). Su contenido lo pone `minna`.
- `Book` no es una tabla: es un **Value Object** (`Data.define`) con el nombre y el rango de
  lecciones (`Book::MINNA_I`, L01–L25). Pasará a la base cuando haga falta editar libros.
- Las claves foráneas de otros packs hacia `lessons` y `plan_weeks` usan `on_delete: :nullify`:
  borrar una semana no rompe nada, y quien apuntaba a ella queda sin semana.

## Tests

`packs/core/test/`: modelos, seeder, `PlanWeekSections` y controlador. Corren con
`bin/rails test` junto con el resto.
