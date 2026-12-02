# Informe: desarrollo con un equipo de agentes (1 de diciembre de 2026)

Qué se hizo en esta sesión, cómo se trabajó con varios agentes en paralelo y en qué estado
queda el proyecto. Sirve como punto de partida para la próxima sesión.

## Resumen

- Se montó un **equipo de agentes por roles**, con una regla: Ken toma las decisiones clave de
  diseño y de producto ([equipo-de-agentes.md](../equipo-de-agentes.md)).
- El equipo comparó cómo llevar la app al móvil y Ken decidió: **web primero, pensada para
  el móvil**, con conexión asumida ([ADR 0008](../decisions/0008-web-primero-extensible-a-movil.md)).
- Se hizo cómodo el repaso en el móvil (ya integrado en `experimental/web-movil`).
- **Cinco funcionalidades se desarrollaron en paralelo**, cada una en su rama, y quedaron
  como PRs con las decisiones pendientes de Ken. Nada se ha mergeado.

## 1. El equipo

Las definiciones están en [`.claude/agents/`](../../.claude/agents/).

| Agente | Rol |
|---|---|
| `facilitador` | Fija el objetivo, corta las rondas de discusión y prepara las decisiones para Ken |
| `disenador-interaccion` | Haruki: flujos, gestos y estados, pensando primero en el móvil |
| `disenador-visual` | Aiko: sistema visual, tipografía japonesa y legibilidad |
| `arquitecto` | Arquitectura e implementación, con criterio para no sobreingeniar |
| `evaluador` | Revisión independiente: juzga el resultado sin conocer el razonamiento del autor |
| `pedagogo` | ¿Esto ayuda a aprender? Repetición espaciada y *Minna* |
| `estudiante` | Reacciona al flujo como usuario real, en el móvil |

Diseño son dos roles a propósito: Ken quería más de una mirada en lo visual y en la
interacción.

## 2. Cómo se trabajó

### 2.1 Decidir: la estrategia móvil

Primero hubo una ronda de propuestas en paralelo con cinco roles (arquitecto, los dos
diseñadores, pedagogo y estudiante). Luego, una crítica del evaluador sobre la propuesta
combinada, sin las justificaciones de los autores. Por último, una síntesis con opciones y
recomendaciones para Ken.

- **Coincidencia unánime:** web responsiva + PWA, y Hotwire Native solo si hiciera falta. Se
  descartan Capacitor y una app nativa contra una API.
- **Lo que corrigió el evaluador:** no meter FSRS en el navegador (el servidor es la única
  fuente de verdad, ADR 0004), hacer copias externas antes de exponer nada a internet,
  quitar el gesto de deslizar para calificar (choca con el «atrás» de iOS) y dejar las
  notificaciones fuera del plan inicial.
- **Lo que decidió Ken:** prioridad a la web, conexión asumida (sin repaso sin conexión),
  AWS como hosting futuro, barra inferior en el móvil, edición solo en el escritorio,
  Mincho, modo oscuro y 朱 como acento.

### 2.2 Construir en paralelo

```mermaid
flowchart LR
  B[experimental/web-movil] --> W1[wt-plan<br/>feat/plan]
  B --> W2[wt-movil<br/>feat/movil]
  B --> W3[wt-sanguijuelas<br/>feat/sanguijuelas]
  B --> W4[wt-lecciones<br/>feat/lecciones]
  B --> W5[wt-guia<br/>feat/guia]
  W1 & W2 & W3 & W4 & W5 --> E{evaluador}
  E -- cambios --> W1 & W2 & W3 & W4 & W5
  E -- aprobado --> PR[PR con las decisiones de Ken]
```

- **Un desarrollador (`arquitecto`) por funcionalidad**, cada uno en su propio git worktree
  (`Escritorio/wt-<nombre>`) y en su rama `feat/<nombre>`.
- **Una base de datos de test por agente,** con
  `DATABASE_URL=postgres://…/japones_app_test_<nombre>` y el worktree montado en el
  contenedor. Así las suites corrieron en paralelo sin pisarse. Se crean con
  `db:create db:schema:load`, nunca con `db:prepare` ni `db:reset`, porque esos cargan los
  seeds y rompen los tests.
- **Reparto pensado para evitar choques:**
  - solo la guía podía añadir migraciones;
  - lecciones y móvil tocaban la vista de `/review` en líneas distintas;
  - sanguijuelas solo añadía una entrada al menú.
- **Reglas de git:**
  - commits pequeños;
  - al terminar, rebase sobre `experimental/web-movil` y push de la propia rama;
  - nadie podía hacer push a `experimental/web-movil` ni a `main`.
- **El evaluador revisó cada rama** con su propia base de datos. Lo que encontró volvió al
  mismo desarrollador, que conservaba el contexto, para corregirlo.
- **Cuando solo quedaban decisiones,** cada rama se dejó como PR con una sección
  «Decisiones de Ken».
- **La base de desarrollo de Ken no se tocó.** Las cargas de datos quedan como comandos
  para después del merge.

### 2.3 Lo que encontró el evaluador

Detectó problemas reales en todas las ramas. Todos se corrigieron:

| Rama | Hallazgo principal |
|---|---|
| Repaso móvil | La barra fija tapaba «Deshacer» y quedaba por encima del menú lateral |
| `feat/plan` | El inicio suponía semanas de 7 días: con S1 de 15 días diría «día 12 de 7» |
| `feat/movil` | El cajón de «Más» no gestionaba el foco ni `aria-expanded` |
| `feat/sanguijuelas` | Aprobado. Tres detalles, más una tarea para no correr `db:seed` sobre la base real |
| `feat/lecciones` | `minna` usaba `srs` sin declararlo en su `package.yml` |
| `feat/guia` | Cada importación pasaba a tarjeta los grupos que Ken hubiera puesto en papel |

## 3. Lo que quedó hecho

### Integrado en `experimental/web-movil`

- Equipo de agentes y protocolo ([equipo-de-agentes.md](../equipo-de-agentes.md)).
- [ADR 0008](../decisions/0008-web-primero-extensible-a-movil.md): web primero, extensible al
  móvil.
- **Repaso cómodo en el móvil:**
  - botones de calificar fijos abajo, con el área segura;
  - tocar la tarjeta para girarla, sin pistas de teclado en pantallas táctiles;
  - cabecera más compacta;
  - mejor contraste del gris secundario.

### En PR (base `experimental/web-movil`)

| PR | Qué aporta | Datos tras el merge |
|---|---|---|
| [#1](https://github.com/KenMiyake/japones-app/pull/1) Desplazar el plan | Mover una semana y las siguientes N días. Cada semana dura hasta la siguiente. El inicio usa la duración real | `bin/rails plan:calendario_real` |
| [#2](https://github.com/KenMiyake/japones-app/pull/2) Navegación móvil | Barra inferior (Inicio · Repaso · Plan · Más), modo enfocado en `/review` y edición oculta en el móvil | — |
| [#3](https://github.com/KenMiyake/japones-app/pull/3) Tarjetas en lecciones | Sección «Tarjetas» en cada lección y tarjetas Leer para el vocabulario, que no gastan el cupo diario | `bin/rails minna:import` |
| [#4](https://github.com/KenMiyake/japones-app/pull/4) Importar desde la guía | Clave, palabra ancla, frase de ejemplo e historia desde `kanji.txt`, y grupos desde `metodo.md` §5, sin pisar lo escrito | `db:migrate`, luego `minna:import kanji_study:import` |
| [#5](https://github.com/KenMiyake/japones-app/pull/5) Sanguijuelas | Vista `/leeches` con los kanji que más fallas y aviso en el inicio | `bin/rails kanji_study:mnemonics` |

**Orden de merge recomendado:** #1 → #5 → #2 → #3 → #4. Los #2, #3 y #5 tocan la navegación
o la vista de `/review`, así que puede hacer falta un rebase sencillo entre ellos.

## 4. Estado del proyecto

### Funcionalidad

| Área | Estado |
|---|---|
| Contenido de kanji (196 del plan, lecturas, piezas, palabras, mnemotecnia) | ✅ |
| Repaso FSRS (`/review`): Leer, Escribir, Distinguir, deshacer | ✅, cómodo en el móvil |
| Lecciones de *Minna* (kanji, vocabulario, checklist) | ✅ · Tarjetas en la lección en el PR #3 |
| Plan de 8 semanas | ✅ · Desplazar y calendario real en el PR #1 |
| Completar desde la guía (`kanji.txt`, `metodo.md`) | PR #4 |
| Sanguijuelas | PR #5 |
| Navegación móvil | PR #2 |

### Pendiente (en orden)

1. **Decisiones de Ken** en los cinco PRs, y luego merge y carga de datos.
2. **Avance por lecciones** ([ADR 0009](../decisions/0009-avance-por-lecciones.md)): Ken fijó la
   directriz de que el avance principal se organiza por lecciones, no por semanas. Siguiente
   paso: una ronda del equipo con 2–3 opciones (progreso, inicio, orden y cupo de la cola,
   papel de las semanas) para que Ken decida.
3. **Diseño (ADR 0008):** `lang="ja"` en el texto japonés (73 sitios), fuentes servidas por
   la app en lugar de Google Fonts, tokens semánticos de color y **modo oscuro**.
4. **Backlog §6:** mapa de la lección (§1), gramática (§2), ejercicios (§8), recordatorios
   de repaso (§13), enlaces cruzados y audio (solo la estructura: la guía no trae audios).
5. **Para salir a internet** (más adelante; preferencia por AWS):
   - copias externas de la base de datos, con una restauración probada;
   - migración verificada de los datos de Docker;
   - autenticación;
   - zona horaria y hora de corte del día;
   - PWA mínima.

### Deuda conocida

- «Deshacer» deshace el último repaso global, también uno hecho en una lección.
- Con el cajón cerrado, sus enlaces siguen alcanzables con el tabulador en el móvil
  (falta `inert`).
- El contador de la barra inferior hace unas 4 consultas por página.
- 休 no tiene lecturas en la guía.
- Ninguna de las cinco funcionalidades se ha probado todavía en un navegador ni en un móvil
  real.

## 5. Lecciones del método

- **Los roles distintos aportan si piensan distinto.** Pedagogía y estudiante cambiaron
  requisitos (producir el kanji en vez de elegir entre opciones; no perder respuestas). Los
  dos diseñadores discreparon en cosas útiles.
- **El evaluador, sin el razonamiento del autor, encontró algo en todas las ramas.** Es el
  rol que más valor dio por su coste.
- **El paralelismo funciona si se reparte por packs** y se fija de antemano quién puede
  tocar las zonas compartidas (migraciones, layout, componente de la tarjeta).
- **Infraestructura:** en esta ruta de OneDrive el aislamiento automático de worktrees no
  funcionó, y hubo que crearlos a mano fuera del repo. Para los tests en paralelo hace falta
  una base de datos por agente.
