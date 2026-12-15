# Backlog

Trabajo futuro, ordenado por prioridad. Lo ya hecho queda marcado con ✅ y su estado.

## Contexto: integración con la guía de Minna

Hay un segundo repositorio, **Material-Japones**, con una guía de *Minna no Nihongo I* en
Markdown: 25 lecciones (escritas L01–L07 y L13), cada una con 15 secciones fijas. Las que
interesan aquí:

| Sección | Contenido |
|---|---|
| 2 | Gramática, con ejemplos numerados "japonés — español" |
| 4 | Tabla de kanji: kanji, significado, on, kun, compuestos, motivo, prioridad, JLPT |
| 6 | Vocabulario (las palabras marcadas 🔧) |
| 8 | Ejercicios con soluciones |
| 12 | Checklist de la lección |
| 13 | Repaso a +1 día, +1 semana y +1 mes |

Ese repositorio ya genera `kanji/anki/kanji.txt` con 118 kanji (clave, piezas, palabra
ancla, lectura, frase, frase con hueco, traducción, on, kun, lección, pares para
distinguir), y `metodo.md` §5 tiene la lista de pares que se confunden.

Hoy el usuario estudia con una bitácora en ese repositorio y quiere pasarse a esta app en
cuanto tenga pantalla de repaso.

El pack `minna` ya importa las lecciones de la guía leyendo directamente el Markdown
(`bin/rails minna:import`, [ADR 0005](decisions/0005-lecciones-minna-por-secciones.md)).
La guía es el punto de partida, pero desde la importación la app es editable: se abandonó
el principio de "nada se escribe dos veces" y, con él, la necesidad de un JSON intermedio.

## Antes de empezar cualquier punto

Con Docker encendido (`docker compose up -d`), comprobar lo que quedó sin verificar:

- [ ] El estado real (sabido y tarjetas) de los 18 kanji de S1: 英 新 場 地 階 何 語 聞 車 円 百 千 万 国 入 出 男 売.
- [ ] Si existen las filas de los kanji de L07 (父 母 家 族 花 切 送 貸 借 教 習 紙 物, en S3).
- [ ] Si se corrió `bin/rails db:seed` en la base de desarrollo.
- [ ] Si los tests pasan: `docker compose run --rm web bin/rails test`.

## Resumen

| # | Qué | Prioridad | Estado |
|---|---|---|---|
| 1 | Pantalla de repaso (R3) | Alta: requisito para dejar la bitácora | ✅ Hecho (`/review`) |
| 2 | Completar los kanji con `kanji.txt` (clave y frase de ejemplo) | Alta | ✅ Hecho (`kanji_study:import`) |
| 3 | Grupos para distinguir desde la guía | Media | ✅ Hecho (`kanji_study:import`) |
| 4 | Desplazar el plan | Media | ✅ Hecho (por día: «Me atrasé / adelanté N días») |
| 5 | Vista de kanji difíciles ("sanguijuelas") | Media | ✅ Hecho (`/difficult`) |
| 6 | Pack Minna no Nihongo (fases a–g) | Media | En curso: 6a y 6b hechas (lector de lecciones y tarjetas de la lección) |
| 7 | Avance por lecciones ([ADR 0009](decisions/0009-avance-por-lecciones.md)) | Alta | ✅ Hecho (PR #18, [ficha 0009](fichas/0009-inicio-y-leccion-como-unidad.md)) |
| 8 | Tutoriales por funcionalidad | Media | Programado: guía de la lección, «?» por pantalla y el recorrido de primer uso ([ficha 0010](fichas/0010-recorrido-de-primer-uso.md)); faltan las capturas y la revisión de Aiko |

---

## 1. Pantalla de repaso (R3)

**Prioridad:** alta. Es el requisito para que el usuario deje la bitácora de Material-Japones.
Es el paso R3 del [ADR 0004](decisions/0004-repaso-propio-con-fsrs.md).

Qué incluye:

- La cola del día: tarjetas vencidas más las nuevas que caben en el cupo
  (`Srs::ReviewQueue`, `NEW_PER_DAY`).
- Por cada tarjeta: mostrar el anverso, revelar la respuesta, valorar con
  *again / hard / good / easy* y deshacer el último repaso (`srs_reviews` ya guarda el
  estado previo; ver `Srs::Scheduler#undo!`).
- La tarjeta de repaso como componente (ViewComponent, [ADR 0006](decisions/0006-componentes-con-viewcomponent.md)),
  para reutilizarla en la sección de tarjetas de cada lección (punto 6b).

Criterios de aceptación:

- [x] Muestra primero las vencidas y después las nuevas del día, en el orden de `Srs::ReviewQueue`.
- [x] Cada tarjeta se puede revelar, valorar con las cuatro respuestas y deshacer.
- [x] Al valorar, se guarda el repaso y la tarjeta se reprograma con `Srs::Scheduler#review!`.
- [x] Funciona bien en el móvil (se puede repasar con el pulgar, sin scroll horizontal).

## 2. Completar los kanji con `kanji.txt`

**Prioridad:** alta. **Estado:** hecho. Se lee `kanji/anki/kanji.txt` directamente.

```sh
docker compose run --rm web bin/rails minna:import kanji_study:import
```

`minna:import` llena significado, lecturas on/kun y lección de los kanji que están en la
tabla §4 de alguna lección. `kanji_study:import` (pack `kanji_study`, `GuideImporter`)
completa después con `kanji.txt` todos los kanji que ya están en la app, también los que no
están en ninguna tabla §4:

- Campos nuevos en el kanji: **clave** (`keyword`), **palabra ancla** y su lectura
  (`anchor_word`, `anchor_reading`) y **frase de ejemplo** (`example_sentence`,
  `example_cloze`, `example_translation`). Se ven en la ficha, se editan en el formulario y
  la tarjeta Escribir usa la clave y la frase con hueco (si no hay frase, la palabra con hueco).
- La historia de la guía va a la mnemotecnia; la clave, al significado si falta.
- Solo rellena lo vacío, por bloques (la palabra ancla con su lectura; la frase con su hueco
  y su traducción). Nunca pisa la mnemotecnia ni las notas, y no crea kanji.

Criterios de aceptación:

- [x] La importación es idempotente y no pisa lo editado.
- [x] Importa clave y frase de ejemplo (frase, frase con hueco, traducción).
- [x] No pisa `mnemonic` ni `notes` si el usuario ya los escribió.
- [x] Tras importar, `/pending?week=S1`, `S2` y `S3` salen vacíos en significado, lecturas y
  lección. Excepción: 休 (S2) queda sin lecturas porque `kanji.txt` y la L04 no las traen.

Los 31 kanji de `kanji.txt` que no estaban en la app (los de la fase 0, como 一…十, 月,
山, y los de L01 que no están en el plan, como 本, 生, 先, 私) se crean como kanji de
referencia: con su ficha, sin semana y sin tarjetas.

## 3. Grupos para distinguir desde la guía

**Prioridad:** media. **Estado:** hecho, en el mismo `kanji_study:import`.

- Lee los pares y familias de `kanji/metodo.md` §5 y crea los que no existen, por confirmar
  y en la semana más tardía de sus kanji. Una familia que comparte dos o más kanji con un
  grupo existente ya está cubierta y no se toca (en la base actual, 日/目/白, 大/犬/太,
  待/持/特/時 o 間/聞/問/開/閉 conviven con los grupos más pequeños que ya había).
- Un grupo *por confirmar* pasa a *tarjeta* cuando `kanji.txt` ya trae su tarjeta
  Distinguir (cada kanji tiene a los demás en «Parecidos»). Los grupos en papel no se tocan.
- 貸/借 pasa de papel a tarjeta una sola vez, con la migración de datos
  `PromoteKasuKariruGroupToCard` (`bin/rails db:migrate`); `CardSync` le crea su tarjeta
  Distinguir.
- `db/seeds/confusable_groups.csv` y `ConfusableGroupSeeder` se retiraron. Lo que el §5 no
  trae (白/百, 少/小, 泳/水, 短/知, 頭/題…, 日/目 en tarjeta, 千/干 en papel) vive en
  `db/seeds/confusable_groups_extra.csv`, que la importación carga antes que la guía con las
  mismas reglas: una base nueva sale igual que la actual.
- La importación no recuerda lo que hizo: una familia borrada en la app se vuelve a crear
  y un campo vaciado a propósito se vuelve a rellenar (si molesta, lo decide Ken).

Criterios de aceptación:

- [x] Los grupos se crean o actualizan desde la guía, sin duplicar los que ya existen.
- [x] `db/seeds/confusable_groups.csv` deja de ser la fuente de los grupos.
- [x] 貸/借 está en modo *tarjeta* y tiene su tarjeta Distinguir.

## 4. Desplazar el plan

**Prioridad:** media. `plan_weeks.starts_on` lo pone `PlanSeeder` (`DEFAULT_STARTS_ON`,
S1 el 23-11-2026), que no sobrescribe. Ahora se puede mover desde la app.

Hecho:

- Cada semana guarda solo su inicio y dura hasta la víspera de la siguiente (la última, siete
  días). Así la S1 puede durar dos semanas sin columnas nuevas, y `PlanWeek.current` es la
  última semana que ya empezó y no ha terminado.
- `PlanShift`: "me atrasé / adelanté N días a fecha de D" corre N días, en una transacción,
  todo lo que empieza después de D; la semana en curso ese día se alarga o se acorta.
  No deja esa semana sin días y limita N a ±365. El modelo valida que las semanas no se
  solapen ni se desordenen.
- En `/plan_weeks`, "Me atrasé o me adelanté" (solo escritorio, ADR 0008; fecha de hoy por
  defecto) con vista previa de las nuevas fechas.
- `bin/rails plan:calendario_real` (idempotente) deja el calendario real:
  - S1: del 15-11 al 29-11-2026 (dos semanas).
  - S2: desde el lunes 30-11.
  - S3: desde el lunes 07-12.
  - Luego, de lunes a domingo.

Criterios de aceptación:

- [x] Desplazar a partir de una fecha corre lo que empieza después y deja igual lo anterior.
- [ ] Las fechas reflejan el calendario real del usuario (S1 empieza el 15-11-2026): falta
      correr `bin/rails plan:calendario_real` en la base de desarrollo.
- [x] `PlanWeek.current(hoy)` coincide con la bitácora del usuario (tras correr la tarea, el
      01-12-2026 es la S2).

## 5. Vista de kanji difíciles ("sanguijuelas") en lugar de un estado "difícil"

**Prioridad:** media. No se agrega un estado "difícil": las sanguijuelas se calculan a
partir del historial de repaso.

Qué incluye:

- Listar los kanji con `lapses ≥ 2` o con un *again* en los últimos 7 días.
- Mostrar su mnemotecnia y un enlace para reescribirla.

Hecho: `/difficult` (苦手 Difíciles en el menú; Ken prefirió ese nombre a "sanguijuelas").
La consulta genérica está en srs (`Srs::Card.leeches`, el término de Anki) y la vista en
kanji_study (`KanjiStudy::DifficultKanjis`, una fila por kanji con Leer y Escribir
juntas). El inicio avisa "N kanji que se te resisten" si hay. `/leeches` redirige.
Las notas se cargan con `bin/rails kanji_study:mnemonics` (`MnemonicSeeder`, solo si el
kanji no tiene mnemotecnia; también corre dentro de `db:seed`).

Primeros casos reales, con su nota:

- **地**: 土 a secas, la tierra.
- **場**: tierra con el sol encima (昜), un lugar.
- **階**: la colina 阝 con gradas por las que suben todos (皆), los pisos.

Criterios de aceptación:

- [x] La vista lista los kanji con `lapses ≥ 2` o con un *again* en los últimos 7 días.
- [x] Cada uno muestra su mnemotecnia y enlaza a editarla.
- [ ] 場, 地 y 階 tienen cargada la nota de arriba (en `db/seeds/mnemonics.csv`; falta
  correr `docker compose run --rm web bin/rails kanji_study:mnemonics` en la base de desarrollo).

## 6. Pack Minna no Nihongo

**Prioridad:** media. Pack `minna` ([README](../packs/minna/README.md),
[ADR 0005](decisions/0005-lecciones-minna-por-secciones.md)): cada lección se arma con
secciones (`delegated_type`), así que cada fase agrega un tipo de sección sin tocar los
demás. Lo que se hace en la lección queda en los packs que ya existen: el vocabulario son
palabras de `kanji_study` y las tarjetas serán las mismas de `srs`.

### 6a. Lector de lecciones ✅ (primera parte)

- [x] Página de cada lección (`/lessons/L07`) y lista de lecciones en el menú.
- [x] Kanji curados (§4), enlazados con su ficha; completan lo vacío en `kanji_study`.
- [x] Vocabulario útil: verbos (§5) y alta frecuencia (§6), como palabras de `kanji_study`.
      Lo que no tiene lectura se completa desde la lección.
- [x] Checklist (§12), con casillas que se guardan.
- [x] Mapa de la lección con su estado 🟢 / 🟡 / 🔴 (§1), en la pestaña Mapa. Falta cambiar el estado de un punto desde la app.
- [x] Puntos de gramática de la lección (§2), como texto (pestaña Gramática). Falta el furigana y editarla en la app.

### 6b. Sección de tarjetas

Estudiar la lección hace avanzar el repaso real, casi sin darse cuenta.

- [x] Una sección "Tarjetas" con las `Srs::Card` de los kanji y palabras de la lección,
      que se valoran ahí mismo con el componente de repaso del punto 1 (no son tarjetas nuevas).
- [x] Tarjetas de lectura para el vocabulario de la lección (hoy solo los kanji tienen tarjetas).
- [ ] Los ejemplos numerados de §2 como tarjetas español → japonés en el mismo FSRS.

Deuda: «Deshacer» de /review deshace el último repaso global, también uno hecho en una
lección (la lección ya tiene su propio «Deshacer», que solo toca sus tarjetas). Para que
/review deshaga solo lo suyo haría falta guardar el origen del repaso.

### 6c. Ejercicios

- [ ] Los ejercicios de §8 muestran la solución solo después de responder.
- [ ] Los fallos alimentan la vista de difíciles (punto 5).

### 6d. Repaso de la lección

- [ ] §13 genera recordatorios a +1 día, +1 semana y +1 mes.

### 6e. Enlaces cruzados

- [ ] Se navega kanji ↔ palabra ↔ frase ↔ punto de gramática. Por ejemplo, desde 場 se
      llega a 売り場 y a la frase de la lección donde aparece.

### 6f. Ejercicios con audio

- [ ] Una sección de audio (escuchar y repetir, dictado), con los archivos en Active Storage.

### 6g. Escribir las lecciones en la app

Cuando se acaben las lecciones escritas en la guía (Material-Japones), las siguientes se
escribirán en la app.

- [ ] Crear una lección y sus secciones (kanji, vocabulario, checklist…) desde la interfaz.
- [ ] Editar, reordenar y quitar secciones y sus entradas.
- [ ] Pensado para el escritorio, donde se escribe cómodo
      ([ADR 0008](decisions/0008-web-primero-extensible-a-movil.md)); en el móvil basta con leer.

---

## 7. Avance por lecciones (ADR 0009)

**Prioridad:** alta. **Estado:** hecho en el PR #18, con los ajustes de Aiko, según la
[ficha 0009](fichas/0009-inicio-y-leccion-como-unidad.md) (decidida por Ken el 6 de diciembre).
Directriz de Ken: el avance principal se organiza por lecciones, no por semanas. La ficha
resolvió:

- Inicio (D1): qué muestra al abrir la app (repaso como acción principal y la lección en curso).
- La lección como unidad en la interfaz (D2): la barra superior dice «L05», no «S2», y las semanas
  pasan a ser fechas dentro del plan.
- Progreso de una lección, orden y cupo de la cola de repaso (`new_rank`) y papel de las semanas.

## 8. Tutoriales por funcionalidad

**Prioridad:** media. Al principio había un único tutorial guiado (inicio y menú). Faltaba guiar el uso real,
funcionalidad por funcionalidad. Dos enfoques a decidir (pueden convivir):

- **Desde el inicio de una lección:** abrir la lección, revisar sus kanji y vocabulario, estudiar
  sus tarjetas, marcar el checklist y volver al repaso al día siguiente.
- **Desde el inicio del uso de la app:** primer repaso, la ficha de un kanji, las lecciones, el plan
  y el modo edición.

Decisión de Ken (3 de diciembre): **guía de la lección** y **ayuda «?» en cada pantalla** primero;
el recorrido de primer uso, después del ADR 0009 (que cambiará el Inicio). Cómo funcionan:
[tutorial e i18n](tutorial-e-i18n.md).

Criterios de aceptación:

- [x] Ken elige el enfoque (o ambos) y su orden.
- [x] Guía de la lección (abre cada pestaña, arranca sola la primera vez).
- [x] «?» con la guía de cada pantalla principal (repaso, lista y ficha de kanji, plan).
- [x] Recorrido de primer uso: [ficha 0010](fichas/0010-recorrido-de-primer-uso.md), decidida y programada el 15 de diciembre. Falta verlo en capturas (1440 px y móvil) y que Aiko lo revise.
- [x] Cada tutorial se puede volver a lanzar desde el menú de usuario (私).
- [x] Los textos están en los archivos de traducción, como el tutorial actual ([cómo](tutorial-e-i18n.md)).

## Descartado

- **Exportar a Anki.** Sigue descartado ([ADR 0004](decisions/0004-repaso-propio-con-fsrs.md)):
  la app reemplaza a Anki. No se reabre.

---

## 9. Ritmo por lecciones y sesiones (idea de Ken, 6 de diciembre)

**Prioridad:** por decidir. **Estado:** idea, falta una ficha.

Medir por semanas no convence. Se propone medir el ritmo en lecciones o sesiones por semana, por
ejemplo como rachas, aunque no sean diarias. Una lección podría componerse de sesiones. Antes de
programar, una ficha con Haruki (flujo) y el pedagogo (si ayuda a aprender) que resuelva:

- Qué es una sesión: un bloque de la lección (kanji, vocabulario, tarjetas…) o un rato de estudio.
- Qué cuenta la racha: sesiones por semana con una meta elegida, sin castigar el día que no se
  estudia.
- Qué queda del calendario de semanas del plan.

## 10. Repaso: cronómetro y opción múltiple (idea de Ken, 6 de diciembre)

**Prioridad:** por decidir. **Estado:** idea. **Choca con una decisión vigente:** «Escribir y
Distinguir se practican produciendo, nunca eligiendo entre opciones. Elegir es reconocer, no
recordar.»

- **Cronómetro de reconocimiento:** mide cuánto tardas en girar la tarjeta. Sirve para saber si de
  verdad reconoces el kanji: un acierto lento se parece a «Difícil». No choca con nada; podría
  sugerir la calificación o alimentar la lista de Difíciles.
- **Opción múltiple con kanji de la misma familia como distractores:** sirve para *diagnosticar*
  confusiones (si eliges 待 cuando era 持). Para no romper la decisión, no sustituiría a la tarjeta
  que se recuerda. Iría aparte, como un modo de diagnóstico, o después de girar, sin que cuente
  para el repaso con FSRS.
- Antes de decidir: una ficha con el pedagogo y Haruki.

## 11. Rendimiento en desarrollo

**Medido el 6 de diciembre:**

- Rails resuelve cada página en 0,25–0,4 s, de los cuales la base de datos son 5–20 ms.
- En el navegador, cada página tarda unos 1,9 s. Un `/up` vacío tarda lo mismo y un archivo
  estático, 0,03 s.
- El ~1,5 s de más es del modo desarrollo: Rails revisa en cada petición si cambió el código, a
  través de la carpeta de Windows y OneDrive que Docker monta. En producción no pasa.

Opciones, de más a menos efecto:

- Mover el proyecto al disco de WSL, fuera de OneDrive.
- Ajustar cómo vigila los archivos el modo desarrollo.
- Optimizar la app de verdad (la lección hace 29 consultas). Solo hace falta si después sigue
  lenta.

## 12. Furigana según la lección (idea de Ken, 6 de diciembre)

**Prioridad:** por decidir. **Estado:** idea, falta una ficha. Ya existe el furigana del menú,
con su ajuste de tres estados en el menú 私: al pasar el ratón (por defecto desde el PR #23),
siempre o nunca.

- En cada lección, poner furigana automático a los kanji que **todavía no se espera que sepas**:
  los de lecciones posteriores o los que no están en el plan. Los que ya tocan se leen sin ayuda.
- Un **interruptor general** para desactivarlo, y quizá otro por lección.
- Hay que definir qué es «saber» un kanji en un momento dado: que su lección ya pasó, que su
  tarjeta Leer ya se vio, o que está en Sabidos. Encaja con la regla de «lección hecha»
  (ficha 0009).
- Antes de programar: una ficha con el pedagogo (cuándo la ayuda estorba) y con Aiko (ruby en
  el texto corrido).

