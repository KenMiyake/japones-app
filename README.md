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

## Índice

### Usar la app

| Documento | Qué cuenta |
|---|---|
| [Usar la app a diario](docs/uso-local.md) | Arrancar, actualizar, parar y hacer copias de seguridad en modo producción (puerto 3100). |
| [Qué hace la app y cómo se estudia](docs/funcionalidades.md) | El estudio de cada día, qué hay en cada pantalla y cómo funciona el repaso con FSRS. |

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
| Informes: [1 de diciembre](docs/informes/2026-12-01-desarrollo-con-agentes.md) · [3 de diciembre](docs/informes/2026-12-03-desarrollo-y-decisiones.md) | Qué se hizo en cada sesión y en qué estado quedó. |

### Aprendizajes

| Documento | Qué cuenta |
|---|---|
| [Tailwind vs. Bootstrap 5 + SCSS](docs/aprendizajes/tailwind-vs-bootstrap.md) | Cómo se haría cada componente de la app con el stack del trabajo. |
