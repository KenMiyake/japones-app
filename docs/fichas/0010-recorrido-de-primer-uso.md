# Ficha: Recorrido de primer uso (backlog §8)

- **Fecha:** 15 de diciembre de 2026
- **Estado:** decidida por Ken el 15 de diciembre (A', botón al repaso, guía del repaso solo
  con «?»). Se programa.
- **Origen:** [backlog §8](../backlog.md) y la decisión de Ken del 3 de diciembre: primero la
  guía de la lección y el «?» de cada pantalla (hechos), y el recorrido de primer uso después
  del ADR 0009, que cambió el Inicio ([ficha 0009](0009-inicio-y-leccion-como-unidad.md), PR #18).
  La propuesta A' es de Haruki (interacción), sobre la vista y el boceto: **sin capturas**.

## Objetivo

Quien abre la app por primera vez termina su primera sesión **habiendo hecho su primer repaso**,
no solo habiendo leído sobre la app. Se queda con el mapa justo para volver solo al día
siguiente.

## Lo que hay hoy

| Pieza | Estado |
|---|---|
| Recorrido `general` | Arranca solo la primera vez en el Inicio. Son 11 pasos sobre el **menú** (復習, 計画, 課, 漢字, 今日の課, Editar, «?», colapsar, 私). Se escribió antes del Inicio por lecciones: **no señala nada del Inicio nuevo** (el repaso, la lección de hoy, la tira del libro). |
| Guía `lesson` | 8 pasos. Arranca sola la primera vez que se abre una lección. |
| Guías `review` (4 pasos), `kanjis`, `kanji`, `plan` | Solo con el botón «?». No arrancan solas. |
| Memoria de «ya visto» | Por recorrido y por navegador (`localStorage`). Sin usuarios en la base: un móvil nuevo vuelve a ver todo. |
| Recorridos entre pantallas | No existen. Cada recorrido vive en una sola página. |

Datos que condicionan:

- Hoy la app tiene **un solo usuario** (Ken), que ya la conoce. El recorrido sirve sobre todo
  para un navegador o un móvil nuevo, y para quien la use en el futuro. Por eso conviene que sea
  barato.
- En el móvil el menú lateral está oculto (hay un menú inferior). Así, 8 de los 11 pasos del
  recorrido general salen como tarjeta centrada, sin señalar nada: los 5 del menú lateral y los
  3 que nunca señalan nada.
- D8: el Inicio tiene **una sola acción principal**, el repaso.

## Opciones

### A'. Recorrido general sobre el Inicio, que acaba en el primer repaso (recomendada)

El recorrido general deja de ser el mapa del menú y enseña el Inicio, que ya responde a «qué
hago», «dónde voy» y «cuánto llevo». Son 5 pasos, y el menú se nombra en el último.

```
 1  おかえり                  centrada       Aquí estudias los kanji de Minna no Nihongo, una
                                            lección cada vez. Te enseño el Inicio en un minuto.
 2  復習 Lo primero, cada día  home_review    Tarjetas vencidas y 5 nuevas. Es lo único que
                                            tienes que hacer hoy; con eso basta.
 3  今日の課 Tu lección         home_lesson    La que toca ahora. Desde aquí saltas a sus kanji,
                                            vocabulario, tarjetas o checklist.
 4  El libro                  home_book      Cada casilla es una lección: tinta, hecha; 朱, la
                                            de hoy; punteada, aún sin guía.
 5  Empieza por el repaso     centrada       El menú (a la izquierda; abajo en el móvil) lleva
                                            al plan, las lecciones y los kanji, y el «?» de
                                            cada pantalla la explica.
                                            [ Hacer el primer repaso → ]      Saltar
```

- El botón final lleva al **repaso**, la acción principal (D8). Su guía, de 4 pasos, **no
  arranca sola**: se abre con «?», como hoy (decisión de Ken).
- **Una sola capa al empezar:** 5 globos y, después, el repaso de verdad. La guía de la lección
  **no se encadena**: sigue arrancando sola la primera vez que se abre una lección por cuenta
  propia. Si en esa visita ya se vio el recorrido general, se pospone a la siguiente visita,
  salvo que se llegue a la lección con el botón final del recorrido (el caso sin tarjetas):
  entonces arranca, porque ir a la lección fue lo que se eligió.
- En el móvil, los pasos 2 a 4 señalan algo.
- Salen del recorrido los pasos de Editar, colapsar y 私. Editar ya está en las guías «?» de
  kanji, ficha y plan.

**Coste:** bajo:
- los textos en `tutorial.es.yml`;
- tres `data-tour` en el Inicio, porque el recorrido busca por `data-tour` y no por `id`;
- un paso con botón-enlace en `tour_controller.js`;
- posponer la guía de la lección si en esa visita ya se vio el recorrido general;
- el test de los recorridos.

### A. Igual, pero el botón final abre la lección de hoy

Fue el primer borrador. Encadena la guía de la lección (8 pasos), así que serían 13 globos
antes de estudiar. Además, el cierre compite con el repaso: es una ruptura leve de D8.

### B. Lista de «primeros pasos» en el Inicio

Una tarjeta con 4 o 5 tareas que se tachan solas: primer repaso, abrir la lección, abrir la
ficha de un kanji, ver el plan y probar Editar.
- Se aprende haciendo, pero **rompe D8** mientras dure.
- Hay que guardar el avance y tocar cuatro pantallas.

**Coste:** medio.

### C. Recorrido guiado entre pantallas

Un solo recorrido por Inicio → repaso → lección → ficha → plan, que continúa al cargar cada
página.
- Duplica las guías `lesson` y `review`.
- Depende de que haya tarjetas y guía, y se rompe con cada cambio de pantalla.

**Coste:** alto.

## Estados límite (A')

| Estado | Paso 2 | Paso 3 | Botón final |
|---|---|---|---|
| Normal | Vencidas y nuevas | La lección de hoy | Repaso |
| Sin tarjetas hoy | «Hoy estás al día. Cuando haya tarjetas, estarán aquí.» | Normal | Lección de hoy |
| Lección sin guía | Normal | «Esta se estudia con el libro; márcala como hecha desde su página.» | Repaso |
| Libro terminado | Normal | «Ya no hay lección: queda el repaso diario.» | Repaso |

- **Móvil:** la tira de 25 casillas es pequeña, y el globo del paso 4 no debe taparla. Hay que
  verlo con captura.
- **Quien ya vio el recorrido actual:** no se le repite. La clave nueva solo afecta a los
  navegadores nuevos.

## Decisiones de Ken

**Decidido el 15 de diciembre:**

- Opción A'.
- El botón final lleva al repaso.
- La guía del repaso **no arranca sola**: solo se abre con «?».
- La guía de la lección se pospone si en esa visita ya se vio el recorrido general.
- Salen del recorrido Editar, colapsar el menú y 私. A quien ya vio el recorrido no se le repite.

**Decidido el 15 de diciembre, después de programarlo:** sin tarjetas, el botón final lleva a la
lección de hoy, y su guía quedaba pospuesta por haberse visto el general en esa visita. Ken
decide que en ese caso la guía de la lección sí arranque.

Las preguntas que se plantearon:

1. **¿A', A, B o C?** Recomendación: A'.
2. **El botón final:** ¿al repaso (Haruki) o a la lección de hoy? Recomendación: al repaso. Es
   la acción principal y deja la guía larga de la lección para cuando la abras tú.
3. **La guía del repaso:** ¿arranca sola solo en la primera sesión, al llegar desde el
   recorrido, o siempre la primera vez que se abre el repaso? Recomendación: la primera vez que
   se abre, salvo con cero tarjetas. Es más simple y cubre el caso de saltarse el recorrido.
4. **¿Se pospone la guía de la lección** si ya se vio otra guía en esa visita? Recomendación:
   sí, si sale barato; si no, se deja como está.
5. **¿Salen del recorrido** Editar, colapsar el menú y 私, y no se le repite el recorrido a quien
   ya lo vio? Recomendación: sí a las dos.

## Criterios de aceptación

- [ ] La primera vez en el Inicio, el recorrido señala el repaso, la lección de hoy y el libro.
      En el móvil también.
- [ ] El último paso lleva al repaso (o a la lección, sin tarjetas). La guía del repaso no
      arranca sola.
- [ ] La guía de la lección no arranca en la misma visita en que se vio el recorrido general,
      salvo si se llega a la lección con el botón final del recorrido.
- [ ] Los estados límite tienen su texto.
- [ ] `test/integration/tutorial_test.rb` cubre los `target` nuevos.
- [ ] Capturas del recorrido a 1440 px y en el móvil, con el paso del libro incluido. Aiko las
      revisa.
- [ ] [`tutorial-e-i18n.md`](../tutorial-e-i18n.md) y el backlog §8 quedan al día.
