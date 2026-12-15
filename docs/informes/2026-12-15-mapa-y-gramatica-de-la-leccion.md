# Informe: mapa y gramática de la lección (15 de diciembre de 2026)

Qué se hizo en la rama `feat/lecciones-mapa-y-gramatica` (backlog 6a), cómo se trabajó y qué
falta antes de integrarla. La rama **no está mergeada ni tiene PR**: la sección
[Descripción del PR](#descripción-del-pr) está lista para pegarla cuando se abra.

## Resumen

- Cada lección tiene dos pestañas nuevas importadas de la guía (Material-Japones):
  **Mapa** (§1) y **Gramática** (§2).
- En el Mapa, el estado de cada punto (🟢 dominado, 🟡 en progreso, 🔴 pendiente) se cambia
  con un clic, como las casillas del checklist.
- La ruta por defecto de la guía en `docker-compose.yml` estaba mal y se corrigió.
- **Nada se ejecutó:** en la máquina donde se escribió no había Ruby ni Docker. Ni las
  migraciones ni los tests se han corrido.

## Cómo se trabajó

En tandas cortas y en paralelo, con agentes que se repartieron archivos distintos para no
pisarse:

| Quién | Qué |
|---|---|
| Claude | Sección Gramática (migración, modelo, importador, vista), ruta de la guía, cambio de estado del mapa, documentación |
| Agente 1 | Parser del §2 |
| Agente 2 | Negritas del §2 |
| Agente 3 | Renderizado del §2 real: tablas, listas, cursivas y furigana (`Minna::GrammarHelper`) |
| Agente 4 | Mapa del §1: parser, `MapSection` / `MapPoint`, importador, vista y tests |

El formato del §1 y del §2 se comprobó contra las 8 lecciones escritas de la guía
(L01–L07 y L13): todas traen «Qué cubre», «Al terminar deberías poder» y la tabla «Mapeo
JLPT» (Punto | Nivel | Estado).

## Decisiones tomadas por el camino (para que Ken las confirme)

- **Estado de un punto = el primer emoji de su celda.** «🟢 por oído, 🟡 en cortesía» queda en
  verde, y el resto va a la nota.
- **Las pestañas nuevas van al final** (después de Checklist), para no mover las secciones ya
  importadas. En la guía son §1 y §2: quizá deban ir primero.
- **La importación no pisa lo tuyo:** no cambia la gramática si ya tiene texto, ni el estado de
  un punto que ya existe.
- **Un estado desconocido deja el punto sin estado** (`PATCH /map_points/:id` con
  `status=azul`).
- **Sin gemas nuevas:** el Markdown del §2 lo convierte un renderizador mínimo propio. Escapa
  todo el texto y solo genera sus etiquetas. Si algún día hace falta Markdown completo, habría
  que evaluar una gema (commonmarker).
- **Colores:** verde matcha, amarillo kincha y rojo shu, siempre con su texto para lectores de
  pantalla.

---

## Descripción del PR

**Título:** Mapa y gramática de la lección (backlog 6a)

Cada lección gana dos pestañas importadas de la guía:

- **Mapa** (§1): qué cubre, qué deberías poder hacer al terminar y el mapeo JLPT, punto por
  punto, con su nivel, su estado y su nota, más un recuento por estado. El estado se cambia
  con un clic (tres botones con `aria-pressed`; con Turbo se reemplazan el punto y el
  recuento, sin JavaScript vuelve a la pestaña).
- **Gramática** (§2): los puntos de gramática con sus títulos, tablas, listas, negritas,
  cursivas y furigana (`私[わたし]` → ruby).

### Qué cambia

- `Minna::GuideParser` lee el §1 (`guide.map`: resumen, objetivos y puntos) y el §2
  (`guide.grammar`, el Markdown sin su encabezado).
- Tipos de sección nuevos (`delegated_type`, ADR 0005): `Minna::GrammarSection`, y
  `Minna::MapSection` con `Minna::MapPoint`. Migraciones `20261216000000` y `20261216000100`.
- `Minna::Importer` los crea al final de `SECTIONS` y solo rellena lo vacío.
- `Minna::GrammarHelper` (`grammar_html`, `grammar_inline`): el renderizador del §2, que usa
  también el mapa.
- `Minna::MapPointsController#update` (`PATCH /map_points/:id`) y sus vistas
  (`map_points/_map_point`, `map_sections/_counts`, `update.turbo_stream`).
- `docker-compose.yml`: la guía se monta por defecto desde
  `../../repo-estudio-japones/Material-Japones` (la ruta anterior no existía).
- Documentación: README del pack `minna`, `docs/desarrollo.md` y backlog.

### Tests nuevos o cambiados

- `guide_parser_test.rb`: §1 y §2.
- `importer_test.rb`: secciones en orden, gramática y mapa importados sin pisar lo editado.
- `grammar_section_test.rb`, `map_point_test.rb`: los modelos.
- `lessons_helper_test.rb`: tablas, listas, ruby, negritas y escapado de HTML.
- `lessons_controller_test.rb`: las pestañas Gramática y Mapa.
- `map_points_controller_test.rb`: cambiar el estado con y sin Turbo.
- La guía de prueba (`test/fixtures/files/guide/lecciones/L08.md`) tiene ahora un §1 y un §2.

### Antes de mergear

- [ ] `bin/rails db:migrate` y `bin/rails test`: no se ha ejecutado nada.
- [ ] `bin/tapioca dsl Minna::GrammarSection Minna::MapSection Minna::MapPoint` y pasar los
      tres modelos a `typed: true` (hoy están en `typed: false`).
- [ ] `bin/rails minna:import` para llenar el mapa y la gramática de las 8 lecciones.
- [ ] Capturas de las dos pestañas, en escritorio y móvil, para Aiko. Las tablas del §2 son
      anchas: en el móvil hacen scroll horizontal.
- [ ] Ken decide el orden de las pestañas.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
