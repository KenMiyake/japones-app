# 3. Los datos: Active Record y PostgreSQL

El controlador pide datos, pero quien habla con la base es **Active Record**: el ORM de Rails.
Este capítulo explica cómo convierte Ruby en SQL, cuándo consulta de verdad, cómo guarda de
forma segura y qué garantiza la base.

## 3.1 El patrón Active Record

> **Teoría.** Fowler (*PoEAA*, 2002) describe dos formas de unir objetos y tablas:
> - **Active Record:** un objeto envuelve una fila, y sabe guardarse y buscarse a sí mismo
>   (`kanji.save`, `Kanji.find`). Es simple y directo, y mezcla el dominio con la persistencia.
> - **Data Mapper:** el objeto de dominio no sabe nada de la base, y una capa aparte lo
>   traduce. Es más desacoplado y más trabajoso. Lo usan Hibernate y Ecto.
>
> Rails eligió el primero, y le dio su nombre. El roce entre objetos y tablas relacionales
> tiene nombre propio: ***object-relational impedance mismatch***. Hay herencia frente a
> tablas, grafos de objetos frente a claves foráneas, e identidad frente a clave primaria.

```ruby
class Srs::Card < ApplicationRecord
  belongs_to :reviewable, polymorphic: true
  has_many :reviews, -> { order(:reviewed_at, :id) }, class_name: "Srs::Review"
  scope :unseen, -> { where(state: "new") }
end
```

- Las **columnas** no se declaran en la clase: Active Record las lee del esquema de la base
  al cargar la clase. `card.due_at` existe porque existe la columna `due_at`.
- La **tabla** sale del nombre de la clase en plural (`Kanji` → `kanjis`). Con un namespace se
  fija a mano (`self.table_name = "srs_cards"` en `Srs::Card`) o con un prefijo del módulo
  (`Minna.table_name_prefix` → `minna_lesson_sections`).
- `db/schema.rb` es la foto del esquema que dejan las migraciones. No se edita a mano.

## 3.2 Las consultas son perezosas

`Card.where(state: "new")` **no consulta nada**. Devuelve una `ActiveRecord::Relation`, una
descripción de la consulta que se puede seguir encadenando. El SQL se lanza cuando hace falta
el resultado: `to_a`, `each`, `first`, `count`, `pluck`…

```mermaid
flowchart LR
    A["Card.unseen"] --> B[".of_types(:read)"] --> C[".where.not(new_rank: nil)"] --> D[".by_new_rank"]
    D -- "nada aún: es una Relation" --> E{"¿Se pide el resultado?<br/>first, each, count…"}
    E -- "sí" --> F["Arel arma el árbol de la consulta"]
    F --> G["El adaptador de PostgreSQL<br/>lo convierte en SQL"]
    G --> H[("SELECT … FROM srs_cards<br/>WHERE state = 'new' AND card_type IN ('read')<br/>AND new_rank IS NOT NULL<br/>ORDER BY new_rank ASC NULLS LAST, id")]
```

- Por eso los **scopes** se componen. **En esta app**, `Srs::ReviewQueue#new_cards` encadena
  seis condiciones y lanza pocas consultas.
- **Arel** es la biblioteca que representa el SQL como un árbol de nodos. Un *visitor* lo
  recorre para generar el SQL de cada base. Cuando un scope no basta, se usa Arel directamente
  (`arel_table[:new_rank].asc.nulls_last` en `Card.by_new_rank`).
- Los valores van siempre como **parámetros**, no pegados en el texto del SQL. Así se evita la
  **inyección SQL**: `where(character: params[:id])` es seguro, y `where("character = '#{params[:id]}'")`
  no lo es.

## 3.3 El problema N+1 y la carga anticipada

```ruby
cards = Srs::Card.due(now).limit(20)
cards.each { |card| card.reviewable.character }   # 1 consulta + 20 consultas de kanji = N+1
```

```ruby
cards = Srs::Card.due(now).includes(:reviewable).limit(20)   # 2 consultas en total
```

| Método | Qué hace |
|---|---|
| `includes` | Elige solo entre `preload` y `eager_load` |
| `preload` | Una consulta aparte por asociación (`WHERE id IN (…)`) |
| `eager_load` | Un solo `LEFT OUTER JOIN` (hace falta si filtras por la asociación) |

**En esta app** el log del servidor muestra cuántas consultas hace cada página. La lección hacía
29 ([backlog §11](../backlog.md)). `PlanWeek.ordered_with_ends` existe para calcular el fin de
cada semana sin una consulta por semana.

## 3.4 La caché de consultas

Dentro de una request, Active Record guarda el resultado de cada `SELECT`. Si la misma
consulta se repite, devuelve el resultado guardado sin ir a la base. En el log se ve como
`CACHE … SELECT`. Cualquier escritura vacía esa caché. Por eso la barra superior y el Inicio
pueden preguntar ambos por la lección que toca sin pagar dos veces, y además
`NavigationHelper#current_lesson_progress` la memoriza en `@current_lesson_progress`.

## 3.5 Guardar: validaciones, callbacks y restricciones

```mermaid
sequenceDiagram
    autonumber
    participant C as Controlador
    participant M as Modelo (kanji)
    participant DB as PostgreSQL

    C->>M: kanji.update(params)
    M->>M: asigna atributos (y marca qué cambió)
    M->>M: before_validation, validaciones
    alt inválido
        M-->>C: false, kanji.errors con los mensajes
    else válido
        M->>DB: BEGIN
        M->>M: before_save
        M->>DB: UPDATE kanjis SET … WHERE id = …
        M->>M: after_save, p. ej. CardSync.sync_kanji
        M->>DB: COMMIT
        M->>M: after_commit
        M-->>C: true
    end
```

- **Validaciones** (`validates :character, uniqueness: true`): dan mensajes amables, pero no
  garantizan nada si dos requests guardan a la vez.
- **Restricciones de la base** (índices únicos, `NOT NULL`, `CHECK`, claves foráneas): lo
  garantizan siempre. **En esta app** `PlanWeek` valida `last_lesson >= first_lesson` en el
  modelo **y** con un `CHECK` en la base. Lo primero sirve al usuario, y lo segundo protege
  los datos.
- **Callbacks** (`after_save`): **en esta app**, guardar un kanji sincroniza sus tarjetas
  (`KanjiStudy::Kanji` → `CardSync.sync_kanji`), y marcar un sabido reprograma las suyas
  (`KnownKanji`, `after_create`). Son cómodos y garantizan que nada se olvide, pero esconden
  efectos. La regla de esta app es usarlos solo cuando la consecuencia **siempre** debe
  ocurrir, y llamar a un servicio con nombre propio (`CardSync`) en vez de poner la lógica en
  el callback.
- **Dirty tracking**: `saved_change_to_plan_week_id?` dice qué cambió en el último guardado.
  Por eso `CardSync` solo corre cuando cambia algo que afecta a las tarjetas.

## 3.6 Transacciones y ACID

Una **transacción** agrupa varias escrituras: o se aplican todas o ninguna.

```ruby
# Srs::Scheduler#review!
Card.transaction do
  card.reviews.create!(rating:, reviewed_at: now, **log_attributes(result.log))
  card.update!(card_attributes(result.card))
end   # si una falla, la otra se deshace (ROLLBACK)
```

> **Teoría: ACID** (Härder y Reuter, 1983) son las garantías de una transacción:
> - **Atomicidad:** todo o nada.
> - **Consistencia:** las restricciones se cumplen al terminar.
> - **Aislamiento:** las transacciones simultáneas no se pisan.
> - **Durabilidad:** lo confirmado sobrevive a un corte de luz.
>
> PostgreSQL trabaja por defecto en el nivel de aislamiento ***Read Committed***: cada
> sentencia ve lo confirmado hasta ese momento. Es suficiente para casi todo, pero no impide
> que dos transacciones lean el mismo valor y lo actualicen a la vez. Eso se llama ***lost
> update***.

**Bloqueos para evitar el *lost update***:

| Estrategia | Cómo | En esta app |
|---|---|---|
| **Pesimista** | `SELECT … FOR UPDATE`: la segunda transacción espera a que termine la primera | `card.with_lock` en `Scheduler#undo!`. Dos clics en «Deshacer» no deshacen dos repasos. `PlanShift` bloquea todas las semanas (`PlanWeek.ordered.lock`) antes de moverlas |
| **Optimista** | Una columna `lock_version`. Si cambió mientras editabas, el guardado falla | No se usa (un solo usuario) |

## 3.7 Asociaciones polimórficas y `delegated_type`

**En esta app** dos diseños de datos muestran compromisos clásicos:

```mermaid
flowchart LR
    subgraph "Polimórfica (srs)"
        CARD["srs_cards<br/>reviewable_type = 'KanjiStudy::Kanji'<br/>reviewable_id = 45"] -.-> K["kanjis"]
        CARD -.-> W["words"]
        CARD -.-> G["confusable_groups"]
    end
    subgraph "delegated_type (minna)"
        LS["minna_lesson_sections<br/>sectionable_type, sectionable_id"] --> KS["minna_kanji_sections"]
        LS --> VS["minna_vocabulary_sections"]
        LS --> CS["minna_checklist_sections"]
    end
```

- **Polimórfica** (`belongs_to :reviewable, polymorphic: true`): una tarjeta apunta a
  «cualquier cosa». Así `srs` no conoce los kanji: es genérico. El precio es que **la base no
  puede tener una clave foránea**, porque la columna apunta a varias tablas. La integridad la
  mantiene el código (`has_many :srs_cards, dependent: :destroy` en el kanji).
- **`delegated_type`**: una tabla común (la sección, con su posición y su título) y una tabla
  por tipo, con lo propio de cada uno. Agregar un tipo de sección es agregar una tabla, sin
  tocar las demás ([ADR 0005](../decisions/0005-lecciones-minna-por-secciones.md)).

> **Teoría.** Fowler describe tres formas de guardar jerarquías:
> - ***Single Table Inheritance***: una tabla con todas las columnas;
> - ***Class Table Inheritance***: una tabla por clase, unidas;
> - ***Concrete Table Inheritance***: una tabla completa por clase concreta.
>
> `delegated_type` es una variante de la segunda.

## 3.8 Migraciones: el esquema como código

```ruby
class AddCompletedAtToLessons < ActiveRecord::Migration[8.1]
  def change
    add_column :lessons, :completed_at, :datetime
  end
end
```

- Cada migración tiene una marca de tiempo. La tabla `schema_migrations` guarda cuáles ya se
  aplicaron. `db:migrate` aplica las pendientes en orden y regenera `db/schema.rb`.
- `change` sabe deshacerse solo (`rollback`) en las operaciones reversibles.
- Una **migración de datos** cambia filas, no columnas. **En esta app**,
  `PromoteKasuKariruGroupToCard` pasó una familia de papel a tarjeta.
- **En esta app**, el servicio de producción corre `db:prepare` al arrancar
  (`bin/docker-entrypoint`), así que una actualización aplica sus migraciones sola.

## 3.9 Siembras e importaciones idempotentes

Una operación es **idempotente** si repetirla deja el mismo resultado. **En esta app** los
seeders (`PlanSeeder`, `PlanKanjiSeeder`) y las importaciones (`Minna::Importer`,
`KanjiStudy::GuideImporter`) siguen la misma regla: **crear lo que falta y nunca pisar lo
editado** (`find_or_create_by`, y rellenar solo lo vacío). Así se pueden volver a correr
cuando la guía tenga lecciones nuevas sin perder lo que escribiste en la app.

## 3.10 El pool de conexiones, otra vez

Cada hilo de Puma que consulta toma una conexión del pool. Si no hay ninguna libre, espera
(`checkout_timeout`, 5 s por defecto) y después falla con `ConnectionTimeoutError`. Por eso
`max_connections` en `config/database.yml` sale de la misma variable que los hilos de Puma,
`RAILS_MAX_THREADS` ([capítulo 1](01-arranque.md#18-puma-procesos-hilos-y-el-gvl)).

## Para comprobarlo

```ruby
# docker compose run --rm web bin/rails console
Srs::Card.unseen.by_new_rank.to_sql          # el SQL, sin ejecutarlo
Srs::Card.unseen.by_new_rank.explain         # el plan de PostgreSQL
ActiveRecord::Base.logger = Logger.new($stdout)   # ver cada consulta en la consola
KanjiStudy::Kanji.find_by(character: "食").srs_cards.map(&:state)
```

Siguiente: [4. La vista y el navegador](04-vista-y-navegador.md).
