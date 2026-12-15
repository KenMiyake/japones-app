# Qué hace la app y cómo se estudia con ella

La guía de uso: cómo se estudia cada día, qué hay en cada pantalla y cómo funciona el repaso.
Para arrancar la app y mantenerla, ver [Usar la app a diario](uso-local.md).

## Estudiar

1. **Inicio (家).**
   - Arriba, **復習 Repaso**: lo que toca hoy. Es lo primero de cada día.
   - Debajo, **la lección que toca**, con accesos a sus kanji sin ver, su vocabulario, sus
     tarjetas y su checklist.
   - Al final, **cuánto llevas de Minna no Nihongo I**: una casilla por lección; la de hoy, en 朱.
2. **Repaso.**
   - Mira la tarjeta y responde de memoria. Gira con **espacio** o con un clic.
   - Califica con **1–4**: Otra vez, Difícil, Bien o Fácil. Cada botón dice cuándo vuelve la
     tarjeta.
   - **Deshacer** corrige un botón pulsado sin querer. **Esc** o **←** devuelven el menú.
3. **Lección.** Se estudia en orden por sus pestañas: **Kanji → Vocabulario → Tarjetas →
   Checklist**. «Estudiar tarjetas» es la acción principal. Bajo el título, la lección dice
   qué le falta. Está **hecha** con el checklist completo y todas sus tarjetas vistas, o con
   **«Marcar como hecha»** (por ejemplo, si la estudiaste con el libro). Entonces la lección
   que toca pasa a la siguiente.
4. **La barra superior** muestra **今日の課** con la lección de hoy y el botón **«?»**, que guía cada
   pantalla paso a paso. El tutorial general se reabre desde el menú **私**.
   El furigana del menú aparece **al pasar el ratón**; en el menú 私 → «Furigana del menú» se
   cambia a **Siempre** o **Nunca**.
5. **Corregir o completar datos:** botón **«Editar»** arriba, en las pantallas que lo permiten.
   Vuelve a pulsarlo («Editando») para terminar.

**Qué lección toca:** la primera sin hacer desde la semana del plan en la que estás. Si te
adelantas, avanza sola. Si te atrasas o te adelantas mucho, corre el plan desde **計画 Plan**
→ «Editar» → «Me atrasé o me adelanté».


## Pantallas

| Sección | Qué permite |
|---|---|
| Inicio | El repaso de hoy, la lección que toca con sus accesos y el avance de Minna no Nihongo I (lecciones hechas / 25). La primera vez arranca un **tutorial guiado** (se puede volver a ver desde el menú 私); sus textos están en archivos de traducción, listos para otros idiomas ([cómo](tutorial-e-i18n.md)). |
| 復習 Repaso | La sesión de repaso de cada día: tarjetas vencidas y 5 kanji nuevos, girar con espacio y responder con 1–4. Ver [abajo](#repaso-con-repetición-espaciada). |
| 計画 Plan | Ver las 8 semanas (la actual y las provisionales marcadas). Cada semana muestra sus kanji, sus familias de kanji que se confunden y sus lecciones. |
| 課 Lecciones | Las lecciones de Minna importadas de la guía (Material-Japones): kanji curados enlazados con sus fichas, vocabulario útil (verbos y alta frecuencia, que pasa a Palabras) y un checklist que se guarda al marcarlo. Ver [cómo importar](../packs/minna/README.md#importar-la-guía). |
| 未完 Pendientes | Los kanji incompletos, filtrados por semana, lección y lo que falta, para completarlos en la misma fila (lecturas escritas como `ショク、ジキ` / `た.べる`). |
| 漢字 Kanji | Listar por semana (filtro sin recargar), ver la ficha y editar: significado, lecturas on/kun con okurigana, piezas, mnemotecnia, semana y lección. Avisa qué falta completar y si la lección no calza con la semana. |
| 言葉 Palabras | Palabras de ejemplo que se enlazan solas con sus kanji (電車 → 電, 車). Búsqueda mientras se escribe. |
| 部品 Piezas | Componentes de los kanji con tus propios nombres; se crean también desde el formulario del kanji. |
| 区別 Distinguir | Familias de kanji que se confunden (人/入, 待/持/特) con su modo de práctica: tarjeta, papel o por confirmar. |
| 既知 Sabidos | Marcar qué kanji ya sabes, uno a uno o por semana. |

Detalle de modelos, reglas, rutas y Hotwire de cada pack:
[`core`](../packs/core/README.md) · [`kanji_study`](../packs/kanji_study/README.md) ·
[`srs`](../packs/srs/README.md) · [`minna`](../packs/minna/README.md).

## Repaso con repetición espaciada

La app reemplaza a Anki: tiene su propio repaso con el algoritmo **FSRS**
([ADR 0004](decisions/0004-repaso-propio-con-fsrs.md)), en **復習 Repaso** (`/review`) y
con acceso directo desde el inicio. Las tarjetas son **Leer** y **Escribir** por kanji y
**Distinguir** por grupo en modo tarjeta.

- **Cómo se repasa:** se mira el anverso, se gira con **espacio** (o "Mostrar respuesta") y se
  responde con **1–4**: Otra vez, Difícil, Bien, Fácil. Cada botón dice cuándo volverá la
  tarjeta. "Deshacer" anula el último repaso.
- **Leer:** el kanji → lecturas, significado, palabras y mnemotecnia.
- **Escribir:** significado, lecturas y una palabra con el kanji tapado (＿事) → el kanji, sus
  piezas, la mnemotecnia y el orden de trazos. Se escribe en papel antes de girar.
- **Distinguir:** los significados del grupo → cada kanji.

- **Kanji nuevos:** entran **5 por día en el orden de las lecciones** (un kanji sin lección
  cuenta como la primera lección de su semana), cada uno con sus dos tarjetas.
- **Si vienes de Anki:**
  1. En **Sabidos**, marca los kanji que ya sabes: sus tarjetas pasan a *en repaso* y se
     reparten en los próximos 7 días.
  2. Si alguno se te olvidó (como 場, 地 y 階), abre su ficha y, en **Repaso**, presiona
     **Olvidado**: vuelve hoy para reaprenderlo.
- En la ficha de cada kanji, la sección **Repaso** muestra el estado de cada tarjeta y cuándo
  toca repasarla.
