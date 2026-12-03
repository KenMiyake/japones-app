# Informe: desarrollo y decisiones (2 y 3 de diciembre de 2026)

Continúa el [informe del 1 de diciembre](2026-12-01-desarrollo-con-agentes.md). Recoge todo lo
desarrollado desde entonces, las decisiones tomadas y en qué estado queda el proyecto. Los
aprendizajes y costes de la metodología con agentes están aparte, en
[`docs/metodologia/`](../metodologia/2026-12-aprendizajes-desarrollo-multiagente.md).

## Resumen

- **`main` está normalizada:** integra todo lo anterior (PRs #1–#7), la iteración «Escritorio 1»
  (PRs #8, #9 y #11) y la documentación (#10). CI está en verde, con **420 tests**.
- **Cambio de prioridad:** el navegador de escritorio va primero. El móvil queda como criterio de
  extensibilidad, no como línea de trabajo aparte.
- **Directriz nueva:** el avance se organiza por lecciones ([ADR 0009](../decisions/0009-avance-por-lecciones.md)).
- **Los datos de la guía están cargados** en la base de desarrollo, con copia de seguridad previa.
- **Estudio del estado del arte** en arquitecturas multiagente, con una propuesta de
  metodología v2 ([síntesis](../metodologia/2026-12-estado-del-arte-y-metodologia-v2.md)).

## 1. Cronología

| Paso | Qué se hizo |
|---|---|
| Revisión de los PRs #1–#6 | Ken comentó cada PR. El equipo aplicó los cambios (abajo) y el evaluador los revisó. |
| CI | `main` estaba en rojo desde que se añadió el CI: Tapioca arrancaba en `development`, donde no hay base. Se arregló (los RBI se verifican en `development` con su propia base) y se regeneraron los RBI de las rutas. |
| Merges a `experimental/web-movil` | Orden #1 → #5 → #2 → #3 → #4 → #6, cada uno con CI sobre la combinación con la base. Conflictos resueltos en el menú, los seeds, el backlog y el rake. |
| Integración en `main` | PR #7: `experimental/web-movil` → `main`. Desde entonces, ramas cortas desde `main`. |
| Carga de datos | Copia de seguridad (`C:\Users\kened\backups\japones\`), migraciones, `minna:import`, `kanji_study:import`, `kanji_study:mnemonics` y `plan:calendario_real`. Los repasos quedan intactos. |
| Crítica de escritorio | 11 capturas reales a 1440 px. Haruki, Aiko y el estudiante las criticaron, y Ken decidió D1–D11 antes de programar. |
| «Escritorio 1» | 3 ramas en paralelo, con capturas de antes y después, revisión del evaluador y de un diseñador, y PRs con capturas (rama `capturas`). |
| Merges a `main` | #8 → #11 → #9 → #10, con CI sobre la combinación. Un conflicto en `application.css` (pestañas y modo edición) se resolvió conservando los dos. |

## 2. Lo que se desarrolló

### Tras la revisión de los PRs #1–#6

| Funcionalidad | Resultado |
|---|---|
| Plan | **Desplazar por día:** «Me atrasé / adelanté N días» desde una fecha, con validaciones (±365 días, la última semana no se alarga). |
| Navegación | **Menú lateral con desplegables** «漢字 Kanji» y «課 Lecciones». |
| Lecciones | **«Deshacer» dentro de la lección:** id firmado y bloqueo de la tarjeta contra el doble clic. |
| Guía | **29 kanji de referencia** creados desde `kanji.txt` y **grupos extra** en el repo, para que una base nueva salga igual que la real. La importación ya no pisa el modo de práctica elegido. |
| Difíciles | Renombrado de «sanguijuelas» a **«Difíciles»** (`/difficult`). |
| Documentación | ADR 0009 (avance por lecciones) e informe del 1 de diciembre. |

### Iteración «Escritorio 1»

| PR | Qué aporta |
|---|---|
| [#8](https://github.com/KenMiyake/japones-app/pull/8) Sistema visual | Interruptor **«Editar» / «Editando»** (lo editable se oculta mientras no se activa), **un solo contenedor**, **repaso enfocado** en el escritorio con el kanji como protagonista y línea de progreso, **朱 con un solo significado** y **Mincho solo para el japonés**. |
| [#9](https://github.com/KenMiyake/japones-app/pull/9) Pestañas en la lección | **Pestañas** Kanji, Vocabulario, Tarjetas y Checklist (una sección a la vez, el ancla elige la pestaña, sin parpadeo). «Estudiar tarjetas», **furigana legible**, vocabulario a dos columnas y lecciones sin escribir agrupadas. |
| [#11](https://github.com/KenMiyake/japones-app/pull/11) Ficha y listas de kanji | Ficha con **← → entre los kanji de la lección**, lecturas legibles, «Eliminar» en la edición y **confirmar el grupo desde la ficha**. Lista con **buscador** y **filtros** Todos · Sabidos · Pendientes · Difíciles. Menú Kanji con 4 entradas. Palabras y Distinguir más claros. |
| [#10](https://github.com/KenMiyake/japones-app/pull/10) Metodología | Aprendizajes, costes, pros y contras del desarrollo con agentes. |

## 3. Decisiones tomadas

### Producto y forma de trabajar

| Decisión | Dónde queda |
|---|---|
| **Prioridad: el navegador de escritorio.** El móvil se decide después; se diseña sin cerrarle la puerta. | Memoria del proyecto y ADR 0008 |
| **El avance se organiza por lecciones,** no por semanas (directriz). Los desarrollos en curso se terminaron tal cual; se aplica en lo que sigue. | [ADR 0009](../decisions/0009-avance-por-lecciones.md) |
| Ramas cortas desde `main`. Lo experimental ya está integrado. | — |
| **Decidir antes de programar,** con fichas o bocetos. Los PRs verifican. | [Metodología](../metodologia/2026-12-aprendizajes-desarrollo-multiagente.md) |
| Los diseñadores critican **capturas reales** de la vista en el computador. | — |
| Cuando solo faltan decisiones, el trabajo queda en PRs que las listan. | — |
| Las lecciones nuevas, cuando se acabe la guía, se escribirán en la app. | Backlog §6 |

### Revisión de los PRs #1–#6

- **Plan:** desplazar por día; el calendario real se aplica con la tarea, no en el seeder.
- **Navegación:** desplegables Kanji y Lecciones; iconos 家 y 他; Pendientes fuera del móvil.
- **Lecciones:** los kanji estudiados en la lección gastan el cupo diario; «Deshacer» en la lección.
- **Guía:** crear los kanji que faltaban como referencia, y pares extra para que una base nueva salga igual.
- **Difíciles:** ese nombre en lugar de «sanguijuelas»; la vista es solo de kanji.
- **Familia:** ya está en el modelo (`ConfusableGroup`). Quedan abiertos guardar su origen (guía o
  manual) y llamarla «familia» en la interfaz.

### Diseño de escritorio (crítica del 2 de diciembre)

| # | Decisión | Estado |
|---|---|---|
| D1 | Inicio con el repaso como acción principal y la lección en curso | Pendiente: ficha del ADR 0009 |
| D2 | La lección como unidad en la interfaz | Pendiente: ficha del ADR 0009 |
| D3 | Mantener los desplegables, aligerar Kanji (buscador y filtros) | ✅ #11 |
| D4 | Interruptor «Editar» por página (no al pasar el ratón: así funciona también en pantallas táctiles) | ✅ #8 |
| D5 | Repaso enfocado en el escritorio, kanji grande y progreso | ✅ #8 |
| D6 | 朱 solo para «hoy», la navegación activa y el kanji resaltado | ✅ #8 |
| D7 | Mincho solo para el japonés | ✅ #8 |
| D8 | Un solo contenedor y un mismo borde izquierdo | ✅ #8 |
| D9 | ← → entre los kanji de la lección | ✅ #11 |
| D10 | «Eliminar» fuera de la ficha | ✅ #11 |
| D11 | Confirmar el grupo desde la ficha | ✅ #11 |
| — | Pestañas en la lección (pedido por Ken) | ✅ #9 |

### Decididas el 3 de diciembre

- **Sin multiagente por ahora:** se avanza concentrados por funcionalidad, con un solo agente que
  programa. Habrá agentes especializados solo para las decisiones de diseño, sobre todo visual,
  construidos para que las decisiones sean orgánicas
  ([metodología v2, §5](../metodologia/2026-12-estado-del-arte-y-metodologia-v2.md)).

- **Los mensajes de error y el botón «Otra vez» siguen en 朱:** es el color de alerta.
- **El modo edición se recuerda entre páginas** hasta que se apague o se cierre el navegador.
- Confirmadas, según las recomendaciones:
  - «Estudiar tarjetas» abre la pestaña Tarjetas y se oculta en ella;
  - las anclas de las pestañas son las actuales (`#vocabulary`…);
  - el punto ocre solo aparece cuando faltan lecturas o lección;
  - Sabidos, Pendientes y Difíciles conservan su pantalla, con un filtro que lleva a ella.

## 4. Estado del proyecto

**Funcionalidad en `main`:**
- Repaso FSRS enfocado, con «Deshacer».
- Lecciones con pestañas y tarjetas (kanji y vocabulario).
- Plan desplazable por día.
- Kanji con ficha navegable, buscador y filtros.
- Kanji difíciles.
- Importación completa desde la guía.
- Modo edición.
- Navegación de escritorio con desplegables. En pantallas pequeñas: barra inferior y modo enfocado.

**Calidad:** 420 tests, CI en verde (seguridad, estilo, tipos, tests y RBI). **No hay tests de
sistema** (navegador): las interacciones en JavaScript (pestañas, modo enfocado, interruptor) no
tienen test automático.

**Datos:**
- 239 kanji (196 del plan), 513 tarjetas, 31 grupos y 0 repasos.
- Calendario real: S1 desde el 15-11.
- Hay palabras de L06, L07 y L13 sin lectura (se completan en la app) y a 休 le faltan lecturas.

## 5. Pendiente (en orden)

1. **Ficha del ADR 0009 (avance por lecciones)** con bocetos: resuelve D1 y D2, el papel de las
   semanas y el orden y cupo de la cola. Ken decide antes de programar.
2. **Tutoriales por funcionalidad** ([backlog §8](../backlog.md)): uno que guíe desde el inicio de
   una lección y otro desde el primer uso de la app. Falta decidir el enfoque.
3. **Piloto de la metodología v2.** El estudio del estado del arte ya está hecho
   ([síntesis y propuesta](../metodologia/2026-12-estado-del-arte-y-metodologia-v2.md)). Falta que
   Ken apruebe la v2 y probarla con la ficha del ADR 0009.
4. **Diseño pendiente del ADR 0008:** `lang="ja"` en el texto japonés, fuentes servidas por la app
   y modo oscuro.
5. **Calidad:**
   - tests de sistema de los flujos clave (repasar, estudiar una lección, modo edición);
   - capturas automáticas en CI;
   - plantilla de PR;
   - evitar que `db:migrate` quite `# typed: false` de `db/schema.rb`.
6. **Contenido:** lecturas pendientes (vocabulario de L06, L07 y L13, y 休) y la decisión de
   guardar el origen de las familias.
7. **Limpieza:**
   - los worktrees de la iteración;
   - las copias de la base (`japones_app_dev_lecciones`, `_ficha` y `_visual`);
   - las ramas ya mergeadas.
