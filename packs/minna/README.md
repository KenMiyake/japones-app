# Pack `minna`

Las **lecciones de *Minna no Nihongo I***, armadas por secciones (Kanji, Vocabulario,
Checklist, Gramática, Mapa) e importadas desde la guía del repositorio Material-Japones. Depende de
[`core`](../core/README.md) (Lesson) y de [`kanji_study`](../kanji_study/README.md)
(el vocabulario son sus palabras; los kanji, sus kanji), y de [`srs`](../srs/README.md)
(la sección Tarjetas usa sus tarjetas y su componente de repaso). Decisión en el
[ADR 0005](../../docs/decisions/0005-lecciones-minna-por-secciones.md).

Namespace: `Minna`, con tablas `minna_*` y nombres relativos (`dom_id` → `checklist_item_1`).

## Modelos

```
Lesson (core) ──< LessonSection ──▶ sectionable (delegated_type)
                                     ├─ KanjiSection ──────< KanjiEntry ──▶ KanjiStudy::Kanji (opcional)
                                     ├─ VocabularySection ─< VocabularyEntry ──▶ KanjiStudy::Word (opcional)
                                     ├─ ChecklistSection ──< ChecklistItem
                                     ├─ GrammarSection (body: el §2 en Markdown)
                                     └─ MapSection ────────< MapPoint (estado green / yellow / red)
```

| Modelo | Qué es |
|---|---|
| `LessonSection` | Una sección de una lección: clave única en la lección (`kanji`), título y posición. |
| `KanjiEntry` | Una fila de la tabla de kanji de la guía (§4): significado, on/kun, compuestos, por qué ahora, prioridad, JLPT. Enlazada con el kanji de la app si existe. |
| `VocabularyEntry` | Un término útil, de los grupos `verbs` (§5) o `high_frequency` (§6). Con lectura, se enlaza con su `KanjiStudy::Word`. |
| `ChecklistItem` | Una casilla del checklist (§12), con su subtítulo y `checked_at`. |
| `GrammarSection` | La gramática de la lección (§2), como texto: un párrafo por bloque y los títulos `###` como títulos. La importación solo la rellena si está vacía. |
| `MapSection` / `MapPoint` | El mapa de la lección (§1): qué cubre, los objetivos y cada punto del mapeo JLPT con su nivel, su estado (🟢 `green`, 🟡 `yellow`, 🔴 `red`) y su nota. El estado se cambia con un clic en la pestaña Mapa; la importación crea los puntos que faltan y no pisa el estado de los que ya existen. |

## Rutas y pantallas

| Ruta | Pantalla |
|---|---|
| `GET /lessons` | Las lecciones importadas enlazan a su página; las demás, en una línea («L08–L12 · sin escribir»). |
| `GET /lessons/L07` | La lección en pestañas: sus secciones y, después del vocabulario, sus tarjetas. El ancla elige la pestaña (`#kanji`, `#vocabulary`, `#tarjetas`, `#checklist`, `#grammar`, `#map`) y también `?tab=`; sin JavaScript se ven todas. |
| `PATCH /checklist_items/:id` | Marcar o desmarcar una casilla (Turbo Stream: casilla y contador). |
| `PATCH /map_points/:id` | Cambiar el estado de un punto del mapa (`status`: green, yellow o red; Turbo Stream: el punto y el recuento). |
| `GET/PATCH /vocabulary_entries/:id/edit` | Completar la lectura de un término; al guardarla se crea su palabra. |

## Importar la guía

```sh
docker compose run --rm web bin/rails minna:import
```

Lee `lecciones/L*.md` de la guía, montada en el contenedor en `/material-japones` (ver
`docker-compose.yml`; por defecto `../../repo-estudio-japones/Material-Japones`, o la ruta de
`MINNA_GUIDE_DIR`). También acepta una ruta: `bin/rails "minna:import[/otra/ruta]"`.

- [`GuideParser`](app/services/minna/guide_parser.rb) lee §1 (el mapa: qué cubre, objetivos y el mapeo JLPT con su estado), §2 (la gramática, tal cual), §4 (kanji curados; salta las
  listas de repaso pasivo), §5 (la tabla principal de verbos), §6 (las tablas *Palabra | Uso*
  o la lista de "Alta frecuencia") y §12 (checklist con sus subtítulos).
- [`ReadingResolver`](app/services/minna/reading_resolver.rb) saca la lectura de la
  furigana (`お土産[みやげ]`), de la kana, de palabras ya conocidas o de la lectura kun del
  kanji (`貸す` → `か(す)`).
- [`Importer`](app/services/minna/importer.rb) crea lo que falta y **nunca pisa** lo
  editado ni lo marcado. En `kanji_study` completa solo lo vacío: lección, significado y
  lecturas de los kanji existentes, y crea las palabras con lectura. No crea kanji. Completa
  también las tarjetas Leer de las palabras enlazadas que no la tengan.

Al terminar lista los avisos: los términos sin lectura, para completarlos en la lección.

## Tarjetas de la lección

La pestaña **Tarjetas** reúne las `Srs::Card` de la lección: Leer y Escribir de sus kanji
(enlazados en la sección Kanji; las crea `KanjiStudy::CardSync`) y Leer de su vocabulario.
No es una `LessonSection` (no se guarda): la dibuja `Minna::LessonCardsComponent`.

- **Tarjetas de vocabulario:** al enlazar una palabra (`VocabularyEntry#link_word!`, que
  también usa el importador) se crea su tarjeta Leer, **sin `new_rank`**: no entra en la
  cola de nuevas de /review ni gasta su cupo. Se introduce al estudiarla en la lección y
  después vuelve sola en /review cuando vence. `minna:import` completa las que falten.
- **Una tarjeta a la vez** ([`LessonCards`](app/services/minna/lesson_cards.rb)): primero
  las vencidas; luego las nuevas (kanji por `new_rank`, después las palabras en el orden
  del vocabulario); y al final las que se están aprendiendo y vencen pronto. Encima, un
  resumen (vencidas, nuevas, aprendiendo, al día); sin pendientes, "Todo al día".
- Se valora con `Srs::ReviewCardComponent` (sin `standalone`): el teclado solo actúa con la
  tarjeta enfocada y la respuesta vuelve a `/lessons/L07?tab=tarjetas#tarjetas` como un
  refresco de Turbo que conserva la posición (`turbo_refreshes_with scroll: :preserve`).
  Turbo pierde el ancla al seguir la redirección: `?tab=` deja abierta la pestaña Tarjetas.
- Debajo, «Último: 食 · Leer · Bien [Deshacer]» (`Srs::LastReviewComponent`): deshace el
  último repaso de una tarjeta de la lección, no uno hecho en /review ni en otra lección.

## Agregar un tipo de sección

1. Un modelo con `include Minna::Sectionable` y su tabla (más las de sus entradas).
2. Su nombre en `Minna::LessonSection::TYPES`.
3. Su partial: `app/views/minna/<tipo>s/_<tipo>.html.erb` (recibe el local `<tipo>`).
4. Crearlo desde el importador (`Importer::SECTIONS`) o desde la app.

## Por dentro

Cómo funciona `minna` por debajo de sus pantallas. Lo general de Rails está en la serie
[Por dentro](../../docs/por-dentro/README.md).

### La importación: de Markdown a filas

`bin/rails minna:import` es una tarea de Rake (`packs/minna/lib/tasks/minna.rake`) que llama a
`Minna::Importer`. Es una tubería en tres etapas: leer, resolver y escribir.

```mermaid
flowchart LR
    MD["lecciones/L*.md<br/>(la guía)"] --> GP["GuideParser<br/>Markdown → structs<br/>(§1 mapa, §2 gramática, §4 kanji,<br/>§5–6 vocabulario, §12 checklist)"]
    GP --> RR["ReadingResolver<br/>¿cómo se lee cada palabra?<br/>furigana, kana, conocidas, kun"]
    RR --> L
    subgraph TXN["Una sola transacción"]
        L["Lesson.find_or_create_by!"] --> S["LessonSection.ensure!<br/>(kanji, vocabulary, checklist)"]
        S --> E["Entradas:<br/>find_or_initialize_by"]
        E --> KS["kanji_study: completa<br/>solo lo vacío"]
        E --> WC["Tarjetas Leer de<br/>las palabras enlazadas"]
    end
    TXN --> RES["Result: qué se creó<br/>y avisos (sin lectura)"]
```

- **Separar el análisis de la escritura.** `GuideParser` no toca la base: devuelve datos.
  Así se prueba con un archivo de ejemplo (`test/fixtures/files/guide`) y sin base de datos.
- **Todo o nada.** Si una lección falla a mitad, no queda ninguna a medias.
- **Idempotente.** `find_or_create_by!` y `find_or_initialize_by` solo crean lo que falta, y lo
  existente nunca se pisa. Se puede correr cada vez que la guía crece.
- **Completa otro pack sin adueñarse de él.** A los kanji les pone lección, significado y
  lecturas solo si están vacíos, y no crea kanji. Las palabras sí las crea, porque el
  vocabulario de la lección las necesita.

### Secciones con `delegated_type`: cómo se dibuja una lección

```mermaid
sequenceDiagram
    autonumber
    participant C as LessonsController (show)
    participant DB as PostgreSQL
    participant V as lessons/show
    participant P as Partial de cada tipo

    C->>DB: Lesson.find_by_code!("L07")
    C->>DB: LessonSection.of_lesson(...).ordered.includes(:sectionable)
    Note over C,DB: includes: una consulta por tipo de sección, no una por sección
    C->>C: LessonCards y LessonProgress
    V->>V: pestañas (una por sección + Tarjetas)
    loop cada pestaña
        V->>P: render del contenido de la sección (sectionable)
        Note over P: Rails elige el partial por la clase:<br/>Minna::KanjiSection → minna/kanji_sections/_kanji_section
    end
```

- `render objeto` busca el partial con `objeto.to_partial_path`, que por convención sale del
  nombre de la clase. Agregar un tipo de sección es agregar un modelo, su tabla y su partial:
  **la vista de la lección no cambia**. Es polimorfismo en la vista.
- Cada contenido incluye `Minna::Sectionable` (un *concern*): `has_one :lesson_section` y
  `delegate :lesson, :title`. Así el contenido puede preguntar por su lección.

### El progreso: tres servicios que se apoyan

```mermaid
flowchart TB
    LC["LessonCards<br/>las tarjetas de una lección:<br/>kanji (por new_rank) + palabras"] --> LP["LessonProgress<br/>¿hecha? ¿qué falta?<br/>(checklist, tarjetas sin ver)"]
    LP --> CL["CurrentLesson<br/>la primera sin hacer desde<br/>la semana actual"]
    LP --> BP["BookProgress<br/>% del libro: hechas / 25"]
    CL --> HOME["Inicio y barra superior<br/>(今日の課)"]
    BP --> HOME
```

- **Una lección está hecha** si `completed_at` (marcada a mano), o si tiene contenido, todas
  sus casillas marcadas y ninguna tarjeta sin ver. `missing` devuelve qué falta en palabras
  («2 tarjetas por ver»), y la página de la lección y el Inicio usan las mismas frases.
- **Sin estado guardado.** Ni «hecha» ni «la lección que toca» son columnas, salvo la marca
  manual. Se calculan en cada request a partir del checklist y de las tarjetas, igual que
  los *leeches* de `srs`. Cuando respondes la última tarjeta, la lección pasa a hecha sin que
  nadie lo anote.
- `CurrentLesson` evalúa `LessonProgress` lección a lección hasta encontrar una sin hacer.
  Para no preguntar a cada lección si tiene contenido, carga de una vez los ids con secciones
  (`with_content`) y se los pasa (`content:`).

### Las tarjetas dentro de la lección

La pestaña Tarjetas no es una sección guardada: la arma `LessonCards` en cada request y la
dibuja `Minna::LessonCardsComponent` con el componente de `srs`.

```mermaid
sequenceDiagram
    autonumber
    participant U as Tú (pestaña Tarjetas)
    participant RC as Srs::ReviewCardComponent
    participant A as POST /review/answers
    participant L as GET /lessons/L07?tab=tarjetas

    RC->>U: tarjeta, con return_to=/lessons/L07?tab=tarjetas#tarjetas
    U->>A: «Bien»
    A-->>U: 303 a return_to
    U->>L: Turbo: refresco con scroll preservado
    L-->>U: la siguiente tarjeta de la lección, y el progreso al día
```

- **El mismo motor, otro sitio.** No hay un «repaso de lección» aparte: es la misma tarjeta,
  el mismo POST y el mismo `Scheduler`. `return_to` es lo único que cambia.
- `?tab=tarjetas` deja abierta la pestaña: el servidor la marca con `aria-selected` y el
  controlador de Stimulus `tabs` la abre. Hace falta porque Turbo pierde el ancla `#tarjetas`
  al seguir una redirección.
- Las palabras tienen tarjeta Leer **sin `new_rank`**: se introducen aquí y no gastan el cupo
  diario de `/review`.

## Tests

`packs/minna/test/`: parser (con una lección de ejemplo en `test/fixtures/files/guide`),
lecturas, importador (idempotencia, no pisar lo editado), helper de furigana y
controladores.
