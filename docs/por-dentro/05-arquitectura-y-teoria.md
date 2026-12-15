# 5. Arquitectura y teoría: por qué la app está hecha así

Los capítulos anteriores cuentan **qué pasa**. Este cuenta **por qué**: las ideas de la
ingeniería de software que hay detrás de Rails y de las decisiones de esta app. Son las que
sirven para leer, y para diseñar, cualquier aplicación web.

## 5.1 MVC: de Smalltalk a la web

> **Origen.** Trygve Reenskaug describió *Model-View-Controller* en 1979, en Xerox PARC, para
> interfaces gráficas en Smalltalk-79. El modelo es el conocimiento del dominio, la vista lo
> muestra y el controlador traduce lo que hace el usuario. Allí los tres convivían en memoria
> y la vista **observaba** al modelo.

En la web no hay memoria compartida entre el navegador y el servidor. La adaptación (llamada
«Model 2» en el mundo Java, a finales de los 90, y popularizada por Struts y luego Rails)
cambia el reparto:

| | MVC clásico (escritorio) | MVC web (Rails) |
|---|---|---|
| Controlador | Recibe eventos del ratón y del teclado | Recibe una request HTTP |
| Vista | Observa al modelo y se redibuja | Se genera una vez por request y se envía |
| Modelo | Objetos vivos en memoria | Objetos que se cargan de la base en cada request |
| Ciclo de vida | Continuo | Uno por request: se crea todo y se descarta |

```mermaid
flowchart LR
    REQ["Request"] --> C["Controlador<br/>(fino: pide y decide)"]
    C --> M["Modelo y servicios<br/>(las reglas del dominio)"]
    M --> DB[("Base de datos")]
    C --> V["Vista<br/>(solo presentación)"]
    V --> RES["Respuesta HTML"]
```

La regla práctica que sale de aquí es **«controlador fino, dominio rico»**. La lógica que vale
fuera de la web (cómo se programa un repaso, cuándo está hecha una lección) no vive en el
controlador. Así se puede usar desde la consola, desde una tarea de Rake, desde un test o
desde otra pantalla.

## 5.2 Capas: presentación, dominio y datos

> **Teoría.** La separación en capas (Fowler, *PresentationDomainDataLayering*; antes,
> Dijkstra con «THE» en 1968) reparte el código según su razón para cambiar. La presentación
> cambia por diseño, el dominio por reglas de negocio, y los datos por cómo se guardan.

| Capa | En Rails | En esta app |
|---|---|---|
| Presentación | Controladores, vistas, helpers, componentes, JS | `Srs::ReviewsController`, `ReviewCardComponent`, `reveal_controller.js` |
| Dominio | Modelos y servicios (*POROs*: *plain old Ruby objects*) | `Srs::Scheduler`, `Srs::ReviewQueue`, `Minna::LessonProgress`, `PlanShift` |
| Datos | Active Record, migraciones, la base | `Srs::Card`, `db/schema.rb` |

Active Record junta dominio y datos en la misma clase. Rails acepta esa mezcla a cambio de
simplicidad. Cuando una regla no pertenece a una sola tabla, **esta app** la saca a un
servicio:
- la cola de repaso mira tarjetas y repasos;
- la lección que toca mira semanas, lecciones, checklist y tarjetas.

## 5.3 Patrones de diseño en esta app

Los patrones tienen nombre para poder hablar de ellos. Los principales catálogos son los de
Gamma y otros (*Design Patterns*, 1994, la «banda de los cuatro») y Fowler (*PoEAA*, 2002).

| Patrón | Catálogo | Qué resuelve | Dónde |
|---|---|---|---|
| **Front Controller** | Fowler | Un punto único que recibe y despacha las requests | El router de Rails |
| **Page Controller** | Fowler | Un objeto por página o acción | Cada controlador |
| **Template View** | Fowler | HTML con marcadores que se rellenan | Las plantillas ERB |
| **Active Record** | Fowler | Un objeto envuelve una fila y sabe guardarse | Todos los modelos |
| **Transaction Script** | Fowler | Un procedimiento por caso de uso | `PlanShift.call`, `Minna::Importer.call` |
| **Adapter** | GoF | Aislar una biblioteca externa tras una interfaz propia | `Srs::Scheduler` es lo único que conoce la gema `fsrs_ruby` |
| **Registry / Plugin** | Fowler / GoF | Que un módulo ofrezca un hueco y otros lo llenen sin que el primero los conozca | `PlanWeekSections`, `Srs::CardFaces` |
| **Template Method** | GoF | Una clase base fija el esqueleto y las hijas rellenan pasos | `Srs::CardFacesComponent` → `KanjiStudy::KanjiCardFacesComponent` |
| **Observer** | GoF | Reaccionar a un cambio sin que quien cambia lo sepa | Callbacks de Active Record (`after_save` → `CardSync`); en el navegador, los eventos de Stimulus |
| **Value Object** | Fowler / Evans | Un valor inmutable sin identidad | `Book`, `PlanWeekSections::Section`, `Minna::BookProgress::Item` (con `Data.define`) |
| **Query Object** | Fowler | Una consulta compleja con nombre propio | `KanjiStudy::PendingQuery`, `Srs::ReviewQueue` |
| **Post/Redirect/Get** | Web | No repetir un POST al recargar | Todos los formularios ([capítulo 2](02-request.md#28-postredirectget)) |

## 5.4 Modularidad: por qué hay packs

> **Teoría.** David Parnas, «On the criteria to be used in decomposing systems into modules»
> (*Communications of the ACM*, 1972), propuso dividir un sistema por **decisiones que pueden
> cambiar**, escondiendo cada una dentro de un módulo (*information hiding*), y no por los
> pasos de un proceso. Stevens, Myers y Constantine (1974) dieron dos medidas:
> - **cohesión**: lo de dentro de un módulo debe estar relacionado;
> - **acoplamiento**: lo que un módulo sabe de los demás debe ser poco.

Una app Rails típica se divide por **tipo técnico**: todos los modelos en `app/models`, todos
los controladores en `app/controllers`. Así, lo que cambia junto (el repaso: su modelo, su
controlador, su vista) queda repartido por todo el árbol. Esta app divide además por
**dominio**, con packs ([ADR 0001](../decisions/0001-packs-por-dominio.md)):

```mermaid
flowchart TB
    APP["app/ (Inicio, layout)"] --> MINNA
    APP --> KS
    APP --> SRS
    MINNA["minna<br/>lecciones de la guía"] --> KS["kanji_study<br/>kanji y palabras"]
    MINNA --> CORE["core<br/>lecciones y semanas"]
    MINNA --> SRS["srs<br/>repetición espaciada"]
    KS --> CORE
    KS --> SRS
```

- **Las dependencias van en un solo sentido y sin ciclos.** `core` y `srs` no dependen de
  nadie. Es el ***Acyclic Dependencies Principle*** de Robert C. Martin: un ciclo convierte
  varios módulos en uno solo, porque ya no se pueden entender ni cambiar por separado.
- **Inversión de dependencias.** `srs` no sabe qué es un kanji, y aun así dibuja tarjetas de
  kanji. Lo consigue así:
  - una tarjeta apunta a «algo repasable» (`reviewable`, polimórfico);
  - cada dominio **registra** cómo se dibuja lo suyo (`Srs::CardFaces.register`).

  El módulo genérico define el hueco y el específico lo llena. Es la *D* de SOLID (*Dependency
  Inversion Principle*): los módulos de alto nivel no dependen de los detalles.
- **Puertos y adaptadores.** Alistair Cockburn (*Hexagonal Architecture*, 2005) propone que el
  núcleo de una app hable con el exterior a través de interfaces propias (puertos), con
  adaptadores que traducen. `Srs::Scheduler` es un adaptador: si mañana se cambia la gema de
  FSRS, solo cambia ese archivo.
- **Contextos delimitados.** Eric Evans (*Domain-Driven Design*, 2003) llama *bounded context*
  a la frontera dentro de la cual una palabra tiene un significado preciso. «Lección» en
  `core` es una referencia del libro, y en `minna` es contenido con secciones. Cada pack es un
  contexto.

> **Monolito modular frente a microservicios.** Separar dominios no exige separar procesos.
> Un **monolito modular** (un solo despliegue y una sola base, con fronteras de código) da
> casi toda la claridad de los microservicios sin la red de por medio: sin latencia, sin
> fallos parciales y sin transacciones distribuidas. Fowler («MonolithFirst», 2015) y
> Shopify (Packwerk, 2020) defienden empezar así.

## 5.5 Sin estado y escalable

Como ningún proceso guarda estado entre requests ([capítulo 1](01-arranque.md#19-qué-queda-en-memoria-al-terminar-el-arranque)),
escalar es añadir procesos detrás de un balanceador. Se llama ***shared-nothing***: los
procesos no comparten memoria y el estado común está en la base. El cuello de botella pasa a
ser la base, y por eso existen las réplicas de lectura, las cachés (Redis, Solid Cache) y las
colas de trabajos en segundo plano (Active Job, Solid Queue). Esta app, con un solo usuario,
no necesita ninguna de las tres.

## 5.6 Correcto por construcción: tipos y restricciones

| Capa de defensa | Qué atrapa | En esta app |
|---|---|---|
| **Restricciones de la base** | Datos imposibles, siempre, aunque el código falle | `CHECK`, índices únicos, claves foráneas con `on_delete` |
| **Validaciones del modelo** | Datos inválidos, con un mensaje para el usuario | `validates` en cada modelo |
| **Tipos estáticos (Sorbet)** | Llamar a un método que no existe o con argumentos de otro tipo, antes de ejecutar | `# typed: true` en la mayoría de los archivos ([ADR 0007](../decisions/0007-sorbet-y-ci-en-github.md)) |
| **Tests** | Que el comportamiento sea el esperado | Minitest en `test/` y en cada pack |
| **Análisis estático** | Estilo (RuboCop) y vulnerabilidades conocidas (Brakeman, bundler-audit) | `bin/ci` |

> **Teoría.** Ruby tiene **tipado dinámico**: los errores de tipo aparecen al ejecutar.
> Sorbet añade **tipado gradual** (Siek y Taha, 2006): cada archivo elige cuánto se comprueba.
> Así se puede tipar un proyecto existente poco a poco.

## 5.7 La pirámide de tests

> **Teoría.** Mike Cohn (*Succeeding with Agile*, 2009) propuso la pirámide: muchos tests
> pequeños y rápidos en la base, y pocos grandes y lentos arriba.

| Nivel | Prueba | En esta app |
|---|---|---|
| Unidad | Un modelo o servicio solo | `packs/srs/test/services/srs/scheduler_test.rb`, `packs/minna/test/services/minna/lesson_progress_test.rb` |
| Componente | Un ViewComponent renderizado | `packs/srs/test/components/srs/review_card_component_test.rb` |
| Integración | Una request completa: router, controlador, vista | `test/integration/tutorial_test.rb`, los tests de controladores |
| Sistema (navegador real) | Clics y JavaScript | No hay: el JavaScript de Stimulus no tiene tests automáticos |

## 5.8 Resumen: el mapa mental

```mermaid
flowchart TB
    subgraph "Arranque (una vez)"
        B1["Bundler y gemas"] --> B2["Railties e initializers"] --> B3["Zeitwerk y packs"] --> B4["Rutas y middleware"]
    end
    subgraph "Cada request (miles de veces)"
        R1["HTTP → Puma (un hilo)"] --> R2["Middleware (Rack)"] --> R3["Router"] --> R4["Controlador"]
        R4 --> R5["Dominio: modelos y servicios"] --> R6["Active Record → SQL → PostgreSQL"]
        R4 --> R7["Vista: ERB, componentes, layout"] --> R8["HTML → navegador"]
    end
    subgraph "En el navegador"
        N1["DOM, CSS y módulos JS"] --> N2["Turbo: navegar sin recargar"] --> N3["Stimulus: comportamiento local"]
    end
    B4 --> R1
    R8 --> N1
    N2 -- "nueva request" --> R1
```

Siguiente: [6. Cómo leer cualquier app Rails](06-leer-cualquier-app-rails.md).

## Lecturas

- Reenskaug, T. (1979). *Models-Views-Controllers* (notas técnicas, Xerox PARC).
- Parnas, D. L. (1972). On the criteria to be used in decomposing systems into modules.
  *Communications of the ACM*, 15(12).
- Stevens, W., Myers, G., Constantine, L. (1974). Structured design. *IBM Systems Journal*, 13(2).
- Härder, T., Reuter, A. (1983). Principles of transaction-oriented database recovery.
  *ACM Computing Surveys*, 15(4).
- Gamma, E., Helm, R., Johnson, R., Vlissides, J. (1994). *Design Patterns*. Addison-Wesley.
- Buschmann, F. y otros (1996). *Pattern-Oriented Software Architecture, vol. 1*. Wiley.
- Fielding, R. T. (2000). *Architectural Styles and the Design of Network-based Software
  Architectures* (tesis doctoral, UC Irvine).
- Fowler, M. (2002). *Patterns of Enterprise Application Architecture*. Addison-Wesley.
- Evans, E. (2003). *Domain-Driven Design*. Addison-Wesley.
- Cockburn, A. (2005). *Hexagonal Architecture* (alistair.cockburn.us).
- Siek, J., Taha, W. (2006). Gradual typing for functional languages. *Scheme Workshop*.
- Cohn, M. (2009). *Succeeding with Agile*. Addison-Wesley.
- Wiggins, A. (2011). *The Twelve-Factor App* (12factor.net).
- Fowler, M. (2015). *MonolithFirst* (martinfowler.com).
- RFC 9110 (2022). *HTTP Semantics*. RFC 9111 (2022). *HTTP Caching*.
- Guías oficiales de Rails: *The Rails Initialization Process*, *Autoloading and Reloading
  Constants*, *Rails on Rack*, *Active Record Query Interface* (guides.rubyonrails.org).
