# Aprendizajes: desarrollo con un equipo de agentes (diciembre de 2026)

Qué se probó, cuánto costó, qué funcionó y qué no, y qué cambiar para diseñar una metodología
más eficiente. **La conclusión principal: la metodología funciona, pero no escala.** El coste
crece con el número de agentes multiplicado por el contexto que cada uno vuelve a cargar, y todo
pasa por un único coordinador.

Cubre dos sesiones (1 y 2 de diciembre de 2026). El informe funcional de la primera está en
[`docs/informes/2026-12-01-desarrollo-con-agentes.md`](../informes/2026-12-01-desarrollo-con-agentes.md).

## 1. Cómo se estructuró

### Roles

Están en [`.claude/agents/`](../../.claude/agents/) y en [`equipo-de-agentes.md`](../equipo-de-agentes.md):

| Rol | Uso real |
|---|---|
| `arquitecto` | Desarrollador: uno por funcionalidad, en paralelo |
| `evaluador` | Revisión independiente de cada rama, sin conocer el razonamiento del autor |
| `disenador-interaccion` (Haruki) y `disenador-visual` (Aiko) | Propuestas y crítica sobre capturas reales |
| `pedagogo`, `estudiante` | Requisitos de aprendizaje y reacción de usuario |
| `facilitador` | En la práctica lo hizo el coordinador, el hilo principal |
| **Coordinador** | Reparte tareas, reenvía hallazgos, espera CI, redacta PRs, mergea y resuelve conflictos |

**Regla:** Ken decide lo clave (diseño, producto, plataforma). Los agentes proponen.

### Ciclos

1. **Ronda de decisión** (estrategia móvil): 5 roles proponen en paralelo, el evaluador critica la
   propuesta combinada sin las justificaciones, el coordinador sintetiza opciones y Ken decide.
2. **Primera tanda (5 desarrolladores en paralelo):** plan, móvil, sanguijuelas, lecciones y guía.
   - Cada desarrollador en su worktree, su rama y su base de datos de test.
   - El evaluador revisa cada rama y los hallazgos vuelven al mismo desarrollador.
   - Al final, PRs con una sección «Decisiones de Ken».
   - La revisión de Ken generó una segunda ronda de cambios en casi todas las ramas.
3. **Crítica de escritorio** sobre 11 capturas reales (Haruki, Aiko y el estudiante). El coordinador
   sintetizó y Ken decidió D1–D11 antes de programar.
4. **Iteración «Escritorio 1» (3 desarrolladores en paralelo):** pestañas de lección, ficha y listas
   de kanji, y sistema visual.
   - Las decisiones ya estaban tomadas.
   - Contrato compartido entre ramas (`data-edit-only`).
   - Capturas de antes y después sobre una copia de los datos reales.
   - Revisión del evaluador y de un diseñador.
   - PRs con las capturas.

### Infraestructura que hubo que montar

- **Worktrees manuales** fuera del repo (`Escritorio/wt-<rama>`). El aislamiento automático de
  worktrees falló en una ruta de OneDrive en Windows.
- **Base de datos por agente:** `DATABASE_URL=…/japones_app_test_<agente>` y el worktree montado
  en el contenedor. Se crea con `db:create db:schema:load`, porque `db:prepare` y `db:reset` cargan
  los seeds y rompen tests.
- **Copia de los datos reales por agente** para las capturas (`pg_dump` → `pg_restore`), con un
  servidor por agente en su propio puerto.
- **Capturas** con Edge sin ventana (`--headless --screenshot`), con un script común y un truco
  para que el tutorial no las tape.
- **Rama huérfana `capturas`** para enseñar las imágenes en los PRs. `gh` no sube imágenes.
- **Reglas de git:** nadie hace push a la rama base, `merge` en vez de `rebase` (forzar el push
  estaba bloqueado) y merge commits para no romper ramas apiladas.

## 2. Gastos

Contadores del sistema por agente; incluyen las reanudaciones. Aproximados.

| Bloque | Agentes | Tokens |
|---|---|---|
| Ronda de estrategia móvil (5 roles) | 5 | 281 k |
| 1.ª tanda: desarrolladores | 5 | 763 k |
| 1.ª tanda: evaluaciones (incluye el repaso móvil) | 8 | 253 k |
| Crítica de escritorio | 3 | 165 k |
| «Escritorio 1»: desarrolladores (la ficha aún en marcha) | 3 | 610 k |
| «Escritorio 1»: evaluaciones y revisiones de diseño | 6 | 225 k |
| **Total en agentes** | **30** | **≈ 2,3 M** |

A eso se suma el **hilo del coordinador**, que no se puede medir desde dentro (se consulta con
`/cost`). Es grande: cada mensaje vuelve a enviar toda la conversación. La caché lo abarata, pero
no es gratis.

**Por tipo de trabajo:**

| Tipo | Tokens | % |
|---|---|---|
| Desarrollo | ~1,37 M | 60 % |
| Rondas de diseño y estrategia | ~0,45 M | 19 % |
| Evaluaciones | ~0,36 M | 16 % |
| Revisiones de diseño sobre capturas | ~0,12 M | 5 % |

**Datos que explican el coste:**

- Un desarrollador reanudado crece hasta **130–230 k** porque cada ronda de correcciones vuelve a
  cargar todo lo anterior. El de la guía, con 4 rondas, llegó a ~226 k.
- **Arranque en frío:** unos 20–40 k por agente solo para orientarse (reglas, ADR, código del área).
- **Modelo menor para revisar:** el evaluador en Sonnet gastó ~19 k frente a 30–48 k en el modelo
  principal, con una revisión de calidad comparable.
- Cada captura de escritorio cuesta miles de tokens, y cada diseñador leyó entre 11 y 22.

## 3. Lo que funcionó

- **El evaluador independiente** es el rol que más rinde por lo que cuesta. Encontró algo real en
  todas las ramas:
  - la barra fija tapaba «Deshacer»;
  - el inicio suponía semanas de 7 días;
  - un doble clic deshacía dos repasos (condición de carrera);
  - la importación pisaba el modo elegido por Ken;
  - números como «010» se leían en octal;
  - `minna` dependía de `srs` sin declararlo;
  - faltaba el marcado de edición.
- **Roles que piensan distinto.** Pedagogía y estudiante cambiaron requisitos: producir en vez de
  elegir, y no perder respuestas. Los dos diseñadores discreparon de forma útil.
- **Paralelismo repartido por packs,** con un contrato explícito para lo compartido: quién puede
  migrar, quién toca el layout y el atributo `data-edit-only`.
- **Una base de datos de test por agente:** las suites corrieron en paralelo sin pisarse.
- **Capturas reales en lugar de leer código:** la crítica de diseño mejoró mucho cuando los
  diseñadores vieron las pantallas.
- **Decidir antes de programar** («Escritorio 1»): menos retrabajo que en la primera tanda.
- **CI en cada PR, y CI sobre la combinación con la rama base antes de mergear:** detectó choques
  semánticos (RBI de rutas, tests del menú) que el merge textual no ve.

## 4. Lo que no funcionó

- **Decisiones después del código.** En la primera tanda, las decisiones iban como casillas en los
  PRs. Cada respuesta de Ken (desplazar por día, desplegables, «Difíciles», crear los kanji)
  provocó otra ronda en casi todas las ramas.
- **Malinterpretar el objetivo.** «Pensar en el móvil» se convirtió en una línea de trabajo
  (rama experimental, funcionalidades móviles, PWA) cuando Ken quería un criterio de diseño dentro
  del trabajo web. Los diseñadores nunca criticaron el escritorio hasta que Ken lo pidió.
- **Agentes largos y reanudados:** el contexto se acumula y cada ronda cuesta más que la anterior.
- **Arranque en frío repetido:** 30 agentes releyendo el mismo repo, sin memoria compartida.
- **El coordinador como cuello de botella:** todo pasa por el hilo principal (reenviar hallazgos,
  esperar CI, reescribir descripciones de PR, resolver conflictos). Su contexto crece y su coste
  también.
- **Infraestructura frágil, que costó tiempo y tokens:**
  - el aislamiento de worktrees falló;
  - los seeds se colaban en la base de test;
  - el volcado del esquema metía ruido de Postgres 18 y quitaba el comentario `# typed: false`;
  - Tapioca arrancaba en `development` y CI llevaba días en rojo sin que nadie lo viera;
  - Docker apagado;
  - una captura con una URL equivocada hizo creer a tres agentes que había un error.
- **Sin navegador interactivo para los agentes:** nadie probó un clic real (responder y volver a la
  pestaña). Solo tests de controlador.
- **Conflictos esperados entre ramas paralelas** (menú, `application.css`, backlog). El coordinador
  los resolvió a mano en cada merge.

## 5. Por qué no escala

- **Coste ≈ agentes × (arranque en frío + contexto acumulado × rondas).** Más paralelismo
  multiplica los arranques, y más rondas multiplican el contexto.
- **Un solo coordinador conversacional:** la coordinación es texto en un hilo que crece sin parar.
  No hay estado compartido estructurado, como un tablero de tareas o una lista de hallazgos.
- **Sin memoria compartida:** lo que aprende un agente (convenciones, trampas de la
  infraestructura, decisiones) no lo hereda el siguiente salvo que el coordinador lo copie a mano
  en el prompt.
- **Revisión síncrona y humana en el bucle por rama:** cada ronda espera a un agente, luego al
  coordinador y luego a Ken.

## 6. Qué probar a continuación (hipótesis a validar)

### Proceso (barato, inmediato)

1. **Decidir antes de programar:** una ficha de una página con boceto por funcionalidad. Los PRs
   solo verifican.
2. **Agentes cortos y efímeros por tarea pequeña,** en lugar de reanudar uno largo. Si hay que
   corregir, un agente nuevo recibe solo el diff y los hallazgos.
3. **Modelos por niveles:** el principal para desarrollar; Sonnet o Haiku para evaluar, criticar
   capturas y tareas mecánicas.
4. **Una revisión por PR, con todo junto,** y un solo diseñador si el cambio es pequeño.
5. **Paralelismo solo con dos o más funcionalidades ya decididas e independientes.** Lo pequeño lo
   hace el coordinador, que ya tiene el contexto.
6. **Tests acotados para los agentes;** la suite completa solo en CI.

### Memoria y contexto compartidos

7. **Una base de conocimiento del repo, precomputada y mantenida:** mapa de packs, convenciones,
   contratos, trampas conocidas y comandos. Todos los agentes la leen en vez de explorar.
   Recortaría el arranque en frío.
8. **Base de datos vectorial para los agentes:** embeddings del código, los ADR, las decisiones de
   Ken y los hallazgos del evaluador, consultables por un servidor MCP para recuperar solo lo
   relevante. Con este stack, **pgvector sobre el Postgres que ya existe** es la opción natural
   para empezar.
9. **Memoria de aprendizajes:** los hallazgos que se repiten (contraste, `data-edit-only`, RBI) se
   convierten en reglas automáticas, como RuboCop, un linter de vistas o una lista de verificación
   en la plantilla del PR, para no gastar tokens en encontrarlos otra vez.

### Arquitectura de agentes

10. **Orquestación con estado explícito** en lugar de mensajes reenviados: un tablero de tareas en
    archivos, issues o una tabla, con estados, dueño y artefactos. El coordinador lee el estado,
    no la conversación.
11. **Revisión como paso de CI:** las comprobaciones automáticas más la revisión del evaluador
    corren solas en el PR, y los hallazgos quedan como comentarios. El coordinador no los reenvía.
12. **Capturas y tests de sistema automáticos en CI** (Capybara a 1440 px y a 375 px): cualquier
    revisor ve las pantallas sin levantar servidores por agente.
13. **Frameworks a evaluar:** la herramienta Workflow de Claude Code (orquestación determinista
    con fases), Claude Agent SDK (subagentes, hooks) y frameworks multiagente generales (grafos de
    estado, equipos por roles). Criterios: estado compartido, memoria, coste por tarea, facilidad
    de depuración y que encajen con git, CI y PRs.

### Métricas para comparar la próxima metodología

- Tokens por PR mergeado.
- Rondas de revisión por PR.
- Hallazgos reales por revisión.
- Rondas de retrabajo provocadas por decisiones tardías.
- Tiempo desde la decisión hasta el merge.

## 7. Siguiente paso propuesto

Un **estudio del estado del arte en arquitecturas multiagente para desarrollo de software**
(orquestación, memoria compartida y recuperación, distribución de roles, evaluación y coste) y,
con él, un piloto pequeño que compare esta metodología con la nueva en las mismas métricas.
