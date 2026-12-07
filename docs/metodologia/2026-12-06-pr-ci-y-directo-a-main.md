# Aprendizajes: desarrollo con PR y CI, y por qué ahora vamos directo a main (6 de diciembre de 2026)

Balance del flujo con rama, pull request, CI en GitHub y merge por orden de Ken, usado del 1 al 6
de diciembre (PRs #1 a #23). Continúa los aprendizajes del
[desarrollo multiagente](2026-12-aprendizajes-desarrollo-multiagente.md) y la
[metodología v2](2026-12-estado-del-arte-y-metodologia-v2.md).

## 1. Cómo trabajamos

1. Una rama corta desde main por cada cambio (`feat/…`, `fix/…`, `docs/…`).
2. Tests, RuboCop y Sorbet en local (Docker), y capturas de escritorio con Edge sin ventana.
3. Push y PR con un resumen, las capturas (rama huérfana `capturas`) y una sección
   «Decisiones de Ken».
4. Esperar el CI de GitHub, de 1 a 2 minutos, con estos jobs:
   - Estilo (RuboCop);
   - Seguridad (Brakeman, bundler-audit e importmap);
   - Tests (Minitest, más una pasada de los seeds);
   - Tipos (Sorbet, y los RBI de Rails al día con `tapioca dsl --verify`).
5. Merge solo cuando Ken lo pedía con esas palabras («mergea el N»).

En 6 días: 23 PRs y unos 30 merges. Hubo PRs encadenados (una ficha que partía del PR de las
decisiones y un desarrollo que partía de la ficha).

## 2. Lo que aportó

- **El CI encontró problemas reales que en local no se veían:**
  - **Avisos de seguridad nuevos** en `rack` y `websocket-driver`. Se publicaron entre un PR y el
    siguiente, y bundler-audit los detectó. El arreglo fue actualizar las dos gemas.
  - **RBI de Rails desactualizados.** El CI verificaba con un entorno distinto al local. Main
    estuvo en rojo hasta que la verificación pasó a hacerse en desarrollo con su propia base
    vacía.
  - **Fallos de los agentes en paralelo.** En la etapa multiagente, todos los PRs fallaron en el
    CI la primera vez: eran tests que dependían de los datos sembrados.
- **Los PRs fueron un buen soporte para decidir.** Cuando solo faltaban decisiones de Ken, el PR
  las listaba, con capturas de antes y después y la verificación. Ken decidía desde el PR.
- **«Mergea el N» evitó merges sin permiso.** Fue útil mientras había varios agentes y cambios
  grandes, como la fusión de la rama experimental o el ADR 0009.
- **Historial ordenado.** Cada cambio tiene su PR, con el qué y el porqué, enlazable desde los
  documentos.

## 3. Lo que costó

- **Tiempo de espera.** Cada PR suma unos 2 minutos de CI más el viaje de ida y vuelta con Ken.
  Para un cambio de CSS de una línea (el furigana a 8 px y luego a 7 px), el proceso duró más que
  el cambio.
- **Tokens.** Cada PR consume tokens en varios pasos:
  - crear la rama;
  - escribir la descripción;
  - subir las capturas a la rama `capturas`;
  - vigilar el CI;
  - mergear;
  - volver a main y reconstruir la app de uso.

  En los cambios pequeños, esa ceremonia gastaba más contexto que el propio código.
- **Esperas de Ken.** Cada cambio pedía un mensaje más («mergea el N») antes de verlo en su app.
  Las iteraciones visuales rápidas (el tamaño y la alineación del furigana, en cuatro rondas) se
  hicieron lentas.
- **Fricción técnica:**
  - los PRs encadenados obligaron a cambiar la base antes de mergear;
  - los avisos de seguridad ajenos al cambio bloquearon un PR de documentación;
  - Docker Desktop en Windows se cayó varias veces durante los ciclos.

## 4. Decisión: directo a main, por ahora

Ken (6 de diciembre): *«Estamos siendo demasiado cuidadosos con los cambios que hacemos, por ahora
no hagamos CI, subamos directo a main.»* Por ahorro de tokens y por rapidez de desarrollo.

Encaja con el momento del proyecto:

- un solo desarrollador, Ken, y un solo agente por funcionalidad;
- uso personal, sin otros usuarios;
- una base de uso separada (`japones_app_production`, ver [uso local](../uso-local.md)), así que un
  error en main no toca los datos de estudio hasta reconstruir la app.

**Cómo se trabaja ahora:**

1. Cambio en main, con los tests locales del área tocada, que son baratos y rápidos.
2. Commit y push directo a main, sin rama, sin PR y sin esperar el CI.
3. Reconstruir la app de uso: `docker compose up -d --build app`.
4. Si quedan decisiones abiertas, se listan en el mensaje a Ken y no en un PR.

**Lo que se mantiene:**

- El CI de GitHub sigue corriendo solo tras cada push. No se espera, pero si se pone en rojo se
  arregla en el siguiente cambio.
- Antes de tocar la base de uso se hace una copia.
- El diseño importante sigue pasando por Aiko o Haruki, con capturas.

## 5. Cuándo volver a PR y CI

Conviene volver al flujo con PR cuando aparezca alguno de estos casos:

- más de una persona, o varios agentes en paralelo, tocando el código;
- otros usuarios, o el despliegue en AWS: main pasa a ser lo que ven otros;
- migraciones que borran o transforman datos;
- un cambio grande que Ken quiera revisar antes, como el ADR 0009;
- el CI de main roto varias veces seguidas: señal de que hace falta el filtro previo.
