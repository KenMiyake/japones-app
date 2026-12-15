# Ficha: Inicio por lecciones y la lección como unidad (ADR 0009)

- **Fecha:** 6 de diciembre de 2026
- **Estado:** decidida por Ken el 6 de diciembre (1A, 2a, 3a, 4c, 5 sí). Programada en el
  PR #18, con los ajustes de Aiko (`ff3113d`).
- **Origen:** [ADR 0009](../decisions/0009-avance-por-lecciones.md) y las decisiones de Ken del
  6 de diciembre ([`decisiones.md`](../diseno/decisiones.md)). La propuesta del Inicio es de
  Haruki (interacción), a partir de la captura del Inicio actual.

## Objetivo

Al abrir la app debe quedar claro qué hacer ahora (el repaso), en qué lección vas y qué toca
hoy en ella, y cuánto llevas del libro. La lección es la unidad; las semanas son fechas.

## Datos reales que condicionan el diseño

| Dato | Valor |
|---|---|
| Lecciones de Minna no Nihongo I | 25, y las 25 existen en la base |
| Lecciones con contenido de la guía | 8: L1–L7 y L13 |
| Kanji en el plan (S1–S8, del 15-11 al 17-01, L1–L17) | 196 |
| Kanji del plan con lección asignada | **81**. Los otros **115** solo tienen semana, y una semana cubre 2–3 lecciones |
| Tarjetas | 513, todas nuevas: aún no hay historial que perder |
| Orden de los kanji nuevos (`new_rank`) | semana, después posición del kanji |

## Propuesta del Inicio (Haruki)

Lo que debe responder, en este orden:

1. **¿Qué hago ahora?** El repaso de hoy. Es la única acción principal.
2. **¿Dónde voy en el libro?** La lección que toca, con sus accesos.
3. **¿Cuánto llevo?** El avance de Minna no Nihongo I, como contexto y no como tarea.
4. **El saludo おかえり** pasa a una línea pequeña. Aiko decide el tamaño exacto.

**Opción A, recomendada: columna de foco.** Sigue D8, una sola acción principal y sirve igual en
el móvil.

```
 今日 · 6 dic                          おかえり
 ────────────────────────────────────────────
 [ 復習  7 tarjetas para hoy            → ]   ← única acción oscura
 ────────────────────────────────────────────
 L05  (hoy)                    Ver lección →
   漢 Kanji de L05        3 sin ver
   語 Vocabulario         12 palabras
   札 Tarjetas de L05     9 nuevas
   ☑ Checklist            4 / 17
 ────────────────────────────────────────────
 Minna no Nihongo I · llevas un 4 %
 ■□□□□□□□□□□□□□□□□□□□□□□□□   8 de 25 con guía
```

La tira tiene 25 casillas, una por lección, como los días del plan:

- hecha: en tinta;
- la de hoy: en 朱, con el sello;
- con guía: con borde;
- sin guía: gris y punteada.

Enseña el % sin esconder que 17 lecciones aún no tienen contenido.

**Opción B: dos columnas** (el libro a la derecha, como cuadrícula de lecciones). El libro se ve
mejor, pero dos zonas compiten, rompe D8 y en el móvil acaba igual que A.

**Estados que hay que diseñar al programar:**

- sin tarjetas para hoy;
- la lección terminada;
- el libro terminado;
- fuera del calendario del plan.

## La lección como unidad (D2, ya decidida)

- **Barra superior:** «今課 L05» en lugar de «今週 S2». Enlaza a la lección que toca y no a la
  semana.
- **Plan:** las semanas siguen como calendario: cada una dice qué lecciones caen en esas fechas.
  «Me atrasé o me adelanté» sigue corriendo las fechas. El plan pasa a ser una pantalla de
  consulta y deja de ser el centro.
- **Lección:** muestra su estado («hecha», o qué le falta) con la misma regla que el Inicio.

## Cola de repaso por lecciones

Los kanji nuevos entran en el orden de las lecciones:

- Con lección: el orden es lección, semana y posición.
- Sin lección (115): toman la **primera lección de su semana** como lección efectiva (por ejemplo,
  un kanji de S3 sin lección cuenta como L06). Así el orden es casi el de hoy.
- El cupo diario sigue en 5. Como las 513 tarjetas son nuevas, reordenar no pierde nada.

El hueco real son los datos: lo ideal es que cada kanji tenga su lección. Eso es tarea de la guía
(L8–L25) y queda fuera de esta ficha.

## Decisiones de Ken

**Decidido el 6 de diciembre:**

- Inicio en columna de foco (A).
- La lección que toca, por calendario ajustado a lo hecho (a).
- % del libro: lecciones hechas / 25, con «n de 25 con guía» (a).
- Lección hecha: checklist completo y tarjetas vistas, o marcada a mano (c).
- Los kanji sin lección toman la primera lección de su semana.

Ken añade que medir por semanas no le convence. Propone pensar el ritmo en lecciones o sesiones
por semana, con lecciones compuestas por sesiones. Queda como idea en el backlog (§9) y no cambia
esta ficha.

Las opciones que se plantearon:


1. **¿Opción A (columna de foco) u opción B (dos columnas)?** Recomendación: A.
2. **¿Qué lección «toca»?**
   - **a) Calendario ajustado a lo hecho (recomendada):** la primera lección sin terminar de la
     semana actual. Hoy daría L04 o L05, y desde mañana L06.
   - b) La primera sin terminar del libro. Es simple, pero hoy te mandaría a L01–L03 si no las has
     cerrado, y se atasca en las lecciones sin guía.
   - c) La eliges tú (una «lección en curso» fija), con a) como valor por defecto.
3. **¿Cómo se mide el % del libro?**
   - **a) Lecciones hechas / 25, con «8 de 25 con guía» al lado (recomendada).** Es honesto, pero
     hoy el techo es 32 % y el número parecerá bajo.
   - b) La media del avance de cada lección. Sube de forma continua, pero es opaca y difícil de
     explicar.
   - c) Kanji vistos / 239. Mide los kanji y no el libro.
4. **¿Cuándo está «hecha» una lección?**
   - a) Con el checklist al 100 %. Es claro, pero ignora las tarjetas.
   - b) Con el checklist al 100 % y ninguna tarjeta de la lección sin ver.
   - **c) Como b), más un «Marcar como hecha» manual (recomendada).** La lección dice qué falta
     («Faltan 2 tarjetas por ver»), y una lección sin contenido nunca está hecha.
5. **Kanji sin lección en la cola:** ¿toman la primera lección de su semana, como se propone?

## Criterios de aceptación

- [x] El Inicio muestra el repaso, la lección que toca con sus 4 accesos y el avance del libro.
- [x] La barra superior dice «L05» y enlaza a la lección que toca (hoy, «今日の課», PR #20).
- [x] Los kanji nuevos entran en el orden de las lecciones; los tests de `CardSync` lo cubren.
- [x] La lección muestra si está hecha o qué le falta.
- [x] Aiko revisa las capturas del Inicio a 1440 px, incluida la legibilidad de la tira de 25.
- [ ] Al acabar, el recorrido de primer uso (backlog §8): [ficha 0010](0010-recorrido-de-primer-uso.md).
