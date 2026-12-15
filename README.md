# japones-app

Una app web para estudiar los kanji de *Minna no Nihongo I*, lección a lección:

- guarda el contenido de cada kanji (significado, lecturas, piezas, mnemotecnia, palabras);
- agrupa en familias los que se confunden (人/入, 待/持/特);
- tiene su propio repaso con repetición espaciada (FSRS), en lugar de Anki;
- sigue el avance del libro por lecciones.

Es de uso personal: no tiene usuarios ni login.

## Arranque rápido

| Para… | Corre | Abre |
|---|---|---|
| Estudiar (modo producción, rápido) | `docker compose up -d app` | <http://localhost:3100> |
| Programar (modo desarrollo) | `docker compose up` | <http://localhost:3000> |

La primera vez, en cualquiera de los dos modos, hay pasos previos: ver
[Usar la app a diario](docs/uso-local.md) o [Desarrollo](docs/desarrollo.md).

Más abajo: el [índice](#índice) de toda la documentación y
[cómo funciona por dentro](#cómo-funciona-por-dentro-un-día-de-estudio), request a request.

## Índice

### Usar la app

| Documento | Qué cuenta |
|---|---|
| [Usar la app a diario](docs/uso-local.md) | Arrancar, actualizar, parar y hacer copias de seguridad en modo producción (puerto 3100). |
| [Qué hace la app y cómo se estudia](docs/funcionalidades.md) | El estudio de cada día, qué hay en cada pantalla y cómo funciona el repaso con FSRS. |

### Aprender y entender la app

Una ruta de lectura, de cero a entender la app entera:

| Documento | Qué cuenta |
|---|---|
| 1. [Ruby y Rails desde cero](docs/ruby-y-rails/README.md) | Un curso en 9 capítulos: el lenguaje (objetos, bloques, clases, metaprogramación) y las convenciones de Rails (modelos, rutas, controladores, vistas, tests), con ejemplos de esta app y ejercicios. |
| 2. [Por dentro](docs/por-dentro/README.md) | Cómo funciona en ejecución, en 6 capítulos: el arranque, el camino de una request, los datos, la vista y el navegador, la arquitectura con su teoría (MVC, REST, patrones, ACID, modularidad) y cómo leer cualquier app Rails. |
| 3. [Un día de estudio por dentro](#cómo-funciona-por-dentro-un-día-de-estudio) | Abajo, en este README: el Inicio, el repaso, calificar y deshacer, request a request. |
| 4. «Por dentro» de cada pack: [`core`](packs/core/README.md#por-dentro) · [`kanji_study`](packs/kanji_study/README.md#por-dentro) · [`srs`](packs/srs/README.md#por-dentro) · [`minna`](packs/minna/README.md#por-dentro) | Los flujos, las reglas y los patrones de cada dominio. |

### Desarrollar

| Documento | Qué cuenta |
|---|---|
| [Desarrollo](docs/desarrollo.md) | Levantar el proyecto con Docker, comandos, problemas frecuentes, calidad y CI (RuboCop, Sorbet, Brakeman), carga de datos e importación de la guía. |
| [Qué hace cada archivo de la raíz](docs/archivos-de-la-raiz.md) | Para qué sirve cada archivo, carpeta, script de `bin/` y archivo de `config/`. |
| [Flujo de la aplicación](docs/flujo-de-la-aplicacion.md) | Cómo viaja una request y cómo funciona Hotwire. |
| [Tutorial e i18n](docs/tutorial-e-i18n.md) | Los recorridos guiados, cómo cambiar sus pasos y cómo añadir otro idioma. |
| [Guía de Rails desde cero](docs/guia-rails-desde-cero.md) | Cómo se construye una app así, paso a paso: Ruby y Rails, Docker, modelos, Hotwire y packs. |

### Arquitectura

| Documento | Qué cuenta |
|---|---|
| [Arquitectura](docs/arquitectura.md) | El stack y la estructura en packs por dominio. |
| [Decisiones de arquitectura (ADR)](docs/decisions/README.md) | Las 9 decisiones de arquitectura, de los packs al avance por lecciones. |
| Packs: [`core`](packs/core/README.md) · [`kanji_study`](packs/kanji_study/README.md) · [`srs`](packs/srs/README.md) · [`minna`](packs/minna/README.md) | Modelos, reglas, rutas e importaciones de cada dominio. |
| [Componentes de UI](app/components/README.md) | Los componentes de ViewComponent. |

### Producto: qué se hace y qué falta

| Documento | Qué cuenta |
|---|---|
| [Backlog](docs/backlog.md) | El trabajo hecho y el pendiente, por prioridad, y las ideas por decidir. |
| [Fichas](docs/fichas/) | Una por funcionalidad, decidida antes de programar: [0009 · Inicio por lecciones](docs/fichas/0009-inicio-y-leccion-como-unidad.md) · [0010 · Recorrido de primer uso](docs/fichas/0010-recorrido-de-primer-uso.md). |

### Diseño

| Documento | Qué cuenta |
|---|---|
| [Sistema de diseño](docs/diseno/sistema.md) | La fuente de verdad del aspecto y del comportamiento: principios, tokens y patrones. |
| [Decisiones de diseño](docs/diseno/decisiones.md) | Cada decisión de diseño con su porqué (D1, D2, D8…). |
| [Fundamentos](docs/diseno/fundamentos.md) | El oficio: crítica, principios visuales y de interacción, tipografía japonesa y accesibilidad. |
| [Evaluación de la crítica](docs/diseno/evaluacion.md) | Cómo se mide la crítica de diseño. Su primera medición: [calibración de Aiko](docs/diseno/calibraciones/2026-12-03-aiko.md). |

### Cómo se trabaja: agentes y metodología

| Documento | Qué cuenta |
|---|---|
| [Equipo de agentes](docs/equipo-de-agentes.md) | Qué agente se usa para qué y el ciclo de una funcionalidad. Las definiciones están en [`.claude/agents/`](.claude/agents/). |
| [PR, CI y directo a main](docs/metodologia/2026-12-06-pr-ci-y-directo-a-main.md) | Balance del flujo con PR y por qué ahora se trabaja directo en `main`. |
| [Aprendizajes del desarrollo multiagente](docs/metodologia/2026-12-aprendizajes-desarrollo-multiagente.md) | Qué se probó con varios agentes en paralelo, cuánto costó y qué cambiar. |
| [Estado del arte y metodología v2](docs/metodologia/2026-12-estado-del-arte-y-metodologia-v2.md) | Síntesis de la investigación que dio la forma de trabajo actual. |
| Informes: [1 de diciembre](docs/informes/2026-12-01-desarrollo-con-agentes.md) · [3 de diciembre](docs/informes/2026-12-03-desarrollo-y-decisiones.md) · [15 de diciembre: mapa y gramática](docs/informes/2026-12-15-mapa-y-gramatica-de-la-leccion.md) | Qué se hizo en cada sesión y en qué estado quedó. |

### Aprendizajes

| Documento | Qué cuenta |
|---|---|
| [Tailwind vs. Bootstrap 5 + SCSS](docs/aprendizajes/tailwind-vs-bootstrap.md) | Cómo se haría cada componente de la app con el stack del trabajo. |

---

## Cómo funciona por dentro: un día de estudio

Esta sección sigue, request a request, lo que pasa en un día normal: abres el Inicio, entras al
repaso, giras una tarjeta, la calificas y deshaces un error. Cada paso dice qué código lo
atiende y qué calcula. Lo general de Rails y Hotwire (middleware, Turbo Frames, Streams,
importmap) está explicado con más detalle en el [flujo de la aplicación](docs/flujo-de-la-aplicacion.md).

### 0. El mapa: quién hace qué

La app es un monolito de Rails que **genera el HTML en el servidor**. No hay API JSON ni
React: el navegador recibe páginas completas, y Hotwire las cambia sin recargar. El código se
reparte en **packs**, uno por dominio ([ADR 0001](docs/decisions/0001-packs-por-dominio.md)).

```mermaid
flowchart LR
    N["Navegador<br/>Turbo + Stimulus"] -- "HTTP :3100 / :3000" --> P["Puma<br/>(contenedor Docker)"]
    P --> R["Router de Rails<br/>config/routes.rb"]
    R --> APP["app/<br/>Inicio, layout, tutorial"]
    R --> CORE["core<br/>lecciones, semanas del plan"]
    R --> KS["kanji_study<br/>kanji, palabras, familias"]
    R --> MI["minna<br/>lecciones por secciones"]
    R --> SRS["srs<br/>tarjetas, cola, FSRS"]
    APP & CORE & KS & MI & SRS --> DB[("PostgreSQL")]
```

| Pack | Sabe de… | No sabe de… |
|---|---|---|
| `core` | Lecciones (`Lesson`), semanas del plan (`PlanWeek`), libros | Kanji, tarjetas |
| `kanji_study` | Kanji, lecturas, palabras, piezas, familias, sabidos. Crea las tarjetas de sus kanji (`CardSync`) | Cómo se programa un repaso |
| `srs` | Tarjetas (`Srs::Card`), repasos (`Srs::Review`), la cola de hoy, el algoritmo FSRS | Qué es un kanji: una tarjeta apunta a «algo repasable» (`reviewable`, polimórfico) |
| `minna` | Las lecciones de la guía por secciones, su progreso y la lección que toca | — |

Las rutas de cada pack viven en `packs/<pack>/config/routes/<pack>.rb` y el router las
carga con `draw(:srs)`, `draw(:minna)`…

### 1. Abres el Inicio: `GET /`

```mermaid
sequenceDiagram
    autonumber
    participant N as Navegador
    participant R as Router
    participant H as HomeController (show)
    participant Q as Srs::ReviewQueue
    participant D as DifficultKanjis
    participant L as Minna::CurrentLesson
    participant B as Minna::BookProgress
    participant V as home/show + layout
    participant DB as PostgreSQL

    N->>R: GET /
    R->>H: root: HomeController, acción show
    H->>Q: counts
    Q->>DB: vencidas y nuevas de hoy
    Q-->>H: { due: 7, new: 10 }
    H->>D: count (kanji que se resisten)
    H->>L: la lección que toca
    L->>DB: semana actual, lecciones, checklist, tarjetas
    L-->>H: LessonProgress de L05
    H->>B: avance de Minna no Nihongo I
    B-->>H: 25 lecciones con su estado
    H->>V: renderiza la vista dentro del layout
    V->>V: sidebar, barra con 今日の課 L05, config del tutorial (JSON)
    V-->>N: 200 OK, HTML completo
```

Lo que calcula cada pieza:

| Pieza | Archivo | Qué responde |
|---|---|---|
| `Srs::ReviewQueue#counts` | `packs/srs/app/services/srs/review_queue.rb` | Cuántas tarjetas vencen hoy y cuántas nuevas caben en el cupo |
| `KanjiStudy::DifficultKanjis` | `packs/kanji_study/app/services/kanji_study/difficult_kanjis.rb` | Los kanji con 2 o más fallos, o con un «Otra vez» en los últimos 7 días |
| `Minna::CurrentLesson` | `packs/minna/app/services/minna/current_lesson.rb` | La primera lección sin hacer desde la semana actual del plan |
| `Minna::LessonProgress` | `packs/minna/app/services/minna/lesson_progress.rb` | Si una lección está hecha y, si no, qué le falta |
| `Minna::BookProgress` | `packs/minna/app/services/minna/book_progress.rb` | El % del libro y el estado de cada una de sus 25 lecciones |

**Cómo se decide la lección que toca** ([ficha 0009](docs/fichas/0009-inicio-y-leccion-como-unidad.md)):

```mermaid
flowchart TB
    A["Hoy"] --> W{"¿Hay una semana del plan<br/>en curso?"}
    W -- "sí" --> F["Empieza por la primera<br/>lección de esa semana"]
    W -- "no" --> G["Empieza por L01"]
    F --> LOOP{"¿Está hecha?"}
    G --> LOOP
    LOOP -- "no" --> T["Es la lección que toca"]
    LOOP -- "sí" --> NXT["Pasa a la siguiente"]
    NXT --> LOOP
    NXT -- "no quedan" --> FIN["Libro terminado:<br/>el Inicio solo ofrece el repaso"]
```

Una lección está **hecha** si se marcó a mano, o si tiene guía, su checklist está completo y no
le quedan tarjetas sin ver. Por eso la lección que toca avanza sola cuando te adelantas.

El layout (`app/views/layouts/application.html.erb`) envuelve todas las páginas: el menú
lateral, la barra superior y el `<body>` con los controladores de Stimulus. En el `<body>`
también va, como JSON, la configuración del recorrido guiado (`TutorialHelper`), que sale de
`config/locales/tutorial.es.yml`.

### 2. El navegador monta la página

```mermaid
flowchart LR
    H["HTML del Inicio"] --> CSS["Tailwind:<br/>un solo CSS"]
    H --> IM["importmap:<br/>Turbo, Stimulus y<br/>los controladores"]
    IM --> ST["Stimulus conecta cada<br/>data-controller"]
    ST --> S1["sidebar<br/>colapsar, cajón móvil"]
    ST --> S2["tour<br/>¿primera vez? arranca el<br/>recorrido general"]
    ST --> S3["furigana<br/>lecturas del menú"]
```

- No hay Webpack ni Node: el navegador carga los módulos de JavaScript tal cual, con un
  *importmap* que traduce nombres a URLs.
- El controlador `tour` mira en `localStorage` si el recorrido general ya se vio. Si no, lo
  arranca a los pocos segundos ([tutorial e i18n](docs/tutorial-e-i18n.md)).
- El estado del menú (colapsado o no) viaja en una cookie. Así el servidor ya lo dibuja
  colapsado y no hay parpadeo.

### 3. Pulsas 復習: `GET /review`

El enlace es normal, pero **Turbo Drive** lo intercepta. Pide la página con `fetch`,
reemplaza el `<body>` y actualiza la URL, sin recargar el CSS ni el JavaScript.

```mermaid
sequenceDiagram
    autonumber
    participant T as Turbo (navegador)
    participant C as Srs::ReviewsController (show)
    participant Q as ReviewQueue
    participant S as Scheduler (FSRS)
    participant V as reviews/show + ReviewCardComponent

    T->>C: GET /review
    C->>Q: next_card
    Q-->>C: la próxima tarjeta (o ninguna)
    C->>Q: counts, reviewed_today
    C->>V: renderiza en modo foco (sin menú lateral)
    V->>S: preview(card): cuándo volvería con cada respuesta
    S-->>V: una fecha por respuesta (Otra vez, Difícil, Bien, Fácil)
    V-->>T: HTML con la tarjeta y sus 4 botones (ocultos)
    T->>T: reemplaza el body y conecta reveal
```

**Qué tarjeta sale** (`ReviewQueue#next_card`):

```mermaid
flowchart TB
    S["next_card"] --> D{"¿Hay vencidas?"}
    D -- "sí" --> DUE["La más atrasada"]
    D -- "no" --> N{"¿Quedan nuevas<br/>en el cupo de hoy?"}
    N -- "sí" --> NEW["La siguiente por new_rank<br/>(orden de las lecciones)"]
    N -- "no" --> LA{"¿Alguna en aprendizaje<br/>vence en 20 min?"}
    LA -- "sí" --> AHEAD["Se adelanta,<br/>para no cortar la sesión"]
    LA -- "no" --> DONE["Listo por hoy,<br/>con la hora del próximo repaso"]
```

- El **cupo** es de 5 *repasables* nuevos al día (5 kanji), no de 5 tarjetas: cada kanji entra
  con sus dos tarjetas, Leer y Escribir.
- `new_rank` es el orden de entrada: lección, semana y posición del kanji. Lo fija
  `KanjiStudy::CardSync` al guardar un kanji. `srs` solo ordena por ese número.
- El día va de medianoche a medianoche en la hora de Santiago.

### 4. Giras la tarjeta: sin ir al servidor

Girar no hace ninguna request. El reverso y los cuatro botones **ya vinieron en el HTML**,
ocultos. El controlador de Stimulus `reveal` solo los muestra.

```mermaid
stateDiagram-v2
    [*] --> Anverso: la página llega
    Anverso --> Reverso: espacio, Enter o clic
    Reverso --> Enviando: 1–4 o un botón
    Enviando --> [*]: POST /review/answers
```

Cada botón es un formulario pequeño (`button_to`) con `card_id`, `rating` y `return_to`. Las
teclas 1–4 pulsan el botón que toca.

### 5. Calificas: `POST /review/answers`

```mermaid
sequenceDiagram
    autonumber
    participant T as Turbo
    participant C as ReviewAnswersController
    participant S as Srs::Scheduler
    participant F as gema fsrs_ruby
    participant DB as PostgreSQL

    T->>C: POST card_id=42, rating=good, return_to=/review
    C->>C: ¿rating es again, hard, good o easy?
    C->>S: review!(card, "good")
    S->>F: next(estado de la tarjeta, ahora, 3)
    F-->>S: nuevo estado y registro del repaso
    S->>DB: BEGIN
    S->>DB: INSERT srs_reviews (con el estado previo)
    S->>DB: UPDATE srs_cards (estado, estabilidad, dificultad, due_at)
    S->>DB: COMMIT
    C-->>T: 303 See Other, Location /review
    T->>T: GET /review: la siguiente tarjeta
```

- **`Srs::Scheduler` es el único archivo que conoce la gema de FSRS**
  ([ADR 0004](docs/decisions/0004-repaso-propio-con-fsrs.md)). Si un día se cambia de gema,
  solo cambia ese archivo.
- El repaso y la tarjeta se guardan en **una transacción**: o se guardan los dos o ninguno.
- **Redirigir tras guardar** (303) evita que recargar la página repita la respuesta.
- `return_to` hace que la misma tarjeta funcione dentro de una lección: tras responder vuelves a
  la lección y no al repaso. Solo acepta direcciones de la propia app.

**La vida de una tarjeta** (los estados de FSRS):

```mermaid
stateDiagram-v2
    [*] --> new: CardSync la crea
    new --> learning: primera respuesta
    learning --> learning: pasos de 1 y 10 min
    learning --> review: la aprendes
    review --> review: Bien o Fácil, intervalos cada vez más largos
    review --> relearning: Otra vez (un fallo, lapse)
    relearning --> review: la recuperas
    new --> review: la marcas como sabida (reparto en 7 días)
```

### 6. Te equivocaste de botón: `POST /review/undo`

```mermaid
sequenceDiagram
    autonumber
    participant T as Turbo
    participant C as ReviewUndosController
    participant S as Scheduler
    participant DB as PostgreSQL

    T->>C: POST /review/undo
    C->>DB: el último repaso
    C->>S: undo!(card)
    S->>DB: SELECT … FOR UPDATE (bloquea la tarjeta)
    S->>S: ¿sigue siendo el último repaso de esa tarjeta?
    S->>DB: DELETE el repaso, UPDATE la tarjeta a su estado previo
    C-->>T: 303 a /review, aviso «Repaso deshecho.»
```

- El repaso guardó el estado anterior de la tarjeta. Deshacer es devolverla a ese estado con
  el *rollback* de FSRS.
- El **bloqueo** impide que dos clics seguidos deshagan dos repasos.
- Desde una lección, «Deshacer» envía el id del repaso **firmado**: no se puede deshacer otro
  repaso cambiando el parámetro.

### 7. El mismo motor dentro de una lección

La pestaña Tarjetas de una lección (`GET /lessons/L05`) usa **el mismo componente de tarjeta y
el mismo `POST /review/answers`**, con `return_to=/lessons/L05`. Lo que estudias ahí avanza el
repaso real.

```mermaid
flowchart LR
    L["/lessons/L05<br/>Minna::LessonCards"] -- "misma tarjeta<br/>(ReviewCardComponent)" --> A["POST /review/answers<br/>return_to=/lessons/L05"]
    A --> S["Scheduler.review!"]
    S --> P["LessonProgress:<br/>¿quedan tarjetas sin ver?"]
    P -- "checklist completo y<br/>todas vistas" --> H["Lección hecha"]
    H --> CL["CurrentLesson pasa a la siguiente:<br/>cambian el Inicio y 今日の課"]
```

### 8. De dónde salen los datos

```mermaid
flowchart LR
    SEED["db/seeds/*.csv<br/>bin/rails db:seed"] --> DB[("PostgreSQL")]
    GUIDE["Repositorio Material-Japones<br/>(guía en Markdown)"] -- "minna:import<br/>kanji_study:import" --> DB
    APP["Lo que editas en la app<br/>(modo Editar)"] --> DB
    DB -- "al guardar un kanji<br/>(after_save)" --> CS["KanjiStudy::CardSync:<br/>crea sus tarjetas<br/>y su new_rank"]
    CS --> DB
```

- El seed y las importaciones son **idempotentes**: solo crean lo que falta y nunca pisan lo
  que editaste ([desarrollo](docs/desarrollo.md#cargar-los-datos-iniciales)).
- Cuando un kanji se crea o cambia de semana, de lección o de posición, `CardSync` crea o
  reordena sus tarjetas. La cola de repaso nunca se edita a mano.
