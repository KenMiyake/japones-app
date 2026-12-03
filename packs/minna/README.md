# Pack `minna`

Las **lecciones de *Minna no Nihongo I***, armadas por secciones (Kanji, Vocabulario,
Checklist) e importadas desde la guía del repositorio Material-Japones. Depende de
[`core`](../core/README.md) (Lesson) y de [`kanji_study`](../kanji_study/README.md)
(el vocabulario son sus palabras; los kanji, sus kanji), y de [`srs`](../srs/README.md)
(la sección Tarjetas usa sus tarjetas y su componente de repaso). Decisión en el
[ADR 0005](../../docs/decisions/0005-lecciones-minna-por-secciones.md).

Namespace: `Minna`, con tablas `minna_*` y nombres relativos (`dom_id` → `checklist_item_1`).

## Modelos

```
Lesson (core) ──< LessonSection ──▶ sectionable (delegated_type)
                                     ├─ KanjiSection ──────< KanjiEntry ──▶ KanjiStudy::Kanji (opcional)
                                     ├─ VocabularySection ─< VocabularyEntry ──▶ KanjiStudy::Word (opcional)
                                     └─ ChecklistSection ──< ChecklistItem
```

| Modelo | Qué es |
|---|---|
| `LessonSection` | Una sección de una lección: clave única en la lección (`kanji`), título y posición. |
| `KanjiEntry` | Una fila de la tabla de kanji de la guía (§4): significado, on/kun, compuestos, por qué ahora, prioridad, JLPT. Enlazada con el kanji de la app si existe. |
| `VocabularyEntry` | Un término útil, de los grupos `verbs` (§5) o `high_frequency` (§6). Con lectura, se enlaza con su `KanjiStudy::Word`. |
| `ChecklistItem` | Una casilla del checklist (§12), con su subtítulo y `checked_at`. |

## Rutas y pantallas

| Ruta | Pantalla |
|---|---|
| `GET /lessons` | Las lecciones importadas enlazan a su página; las demás, en una línea («L08–L12 · sin escribir»). |
| `GET /lessons/L07` | La lección en pestañas: sus secciones y, después del vocabulario, sus tarjetas. El ancla elige la pestaña (`#kanji`, `#vocabulary`, `#tarjetas`, `#checklist`) y también `?tab=`; sin JavaScript se ven todas. |
| `PATCH /checklist_items/:id` | Marcar o desmarcar una casilla (Turbo Stream: casilla y contador). |
| `GET/PATCH /vocabulary_entries/:id/edit` | Completar la lectura de un término; al guardarla se crea su palabra. |

## Importar la guía

```sh
docker compose run --rm web bin/rails minna:import
```

Lee `lecciones/L*.md` de la guía, montada en el contenedor en `/material-japones` (ver
`docker-compose.yml`; por defecto `../material japones repo/Material-Japones`, o la ruta de
`MINNA_GUIDE_DIR`). También acepta una ruta: `bin/rails "minna:import[/otra/ruta]"`.

- [`GuideParser`](app/services/minna/guide_parser.rb) lee §4 (kanji curados; salta las
  listas de repaso pasivo), §5 (la tabla principal de verbos), §6 (las tablas *Palabra | Uso*
  o la lista de "Alta frecuencia") y §12 (checklist con sus subtítulos).
- [`ReadingResolver`](app/services/minna/reading_resolver.rb) saca la lectura de la
  furigana (`お土産[みやげ]`), de la kana, de palabras ya conocidas o de la lectura kun del
  kanji (`貸す` → `か(す)`).
- [`Importer`](app/services/minna/importer.rb) crea lo que falta y **nunca pisa** lo
  editado ni lo marcado. En `kanji_study` completa solo lo vacío: lección, significado y
  lecturas de los kanji existentes, y crea las palabras con lectura. No crea kanji. Completa
  también las tarjetas Leer de las palabras enlazadas que no la tengan.

Al terminar lista los avisos: los términos sin lectura, para completarlos en la lección.

## Tarjetas de la lección

La pestaña **Tarjetas** reúne las `Srs::Card` de la lección: Leer y Escribir de sus kanji
(enlazados en la sección Kanji; las crea `KanjiStudy::CardSync`) y Leer de su vocabulario.
No es una `LessonSection` (no se guarda): la dibuja `Minna::LessonCardsComponent`.

- **Tarjetas de vocabulario:** al enlazar una palabra (`VocabularyEntry#link_word!`, que
  también usa el importador) se crea su tarjeta Leer, **sin `new_rank`**: no entra en la
  cola de nuevas de /review ni gasta su cupo. Se introduce al estudiarla en la lección y
  después vuelve sola en /review cuando vence. `minna:import` completa las que falten.
- **Una tarjeta a la vez** ([`LessonCards`](app/services/minna/lesson_cards.rb)): primero
  las vencidas; luego las nuevas (kanji por `new_rank`, después las palabras en el orden
  del vocabulario); y al final las que se están aprendiendo y vencen pronto. Encima, un
  resumen (vencidas, nuevas, aprendiendo, al día); sin pendientes, "Todo al día".
- Se valora con `Srs::ReviewCardComponent` (sin `standalone`): el teclado solo actúa con la
  tarjeta enfocada y la respuesta vuelve a `/lessons/L07?tab=tarjetas#tarjetas` como un
  refresco de Turbo que conserva la posición (`turbo_refreshes_with scroll: :preserve`).
  Turbo pierde el ancla al seguir la redirección: `?tab=` deja abierta la pestaña Tarjetas.
- Debajo, «Último: 食 · Leer · Bien [Deshacer]» (`Srs::LastReviewComponent`): deshace el
  último repaso de una tarjeta de la lección, no uno hecho en /review ni en otra lección.

## Agregar un tipo de sección

1. Un modelo con `include Minna::Sectionable` y su tabla (más las de sus entradas).
2. Su nombre en `Minna::LessonSection::TYPES`.
3. Su partial: `app/views/minna/<tipo>s/_<tipo>.html.erb` (recibe el local `<tipo>`).
4. Crearlo desde el importador (`Importer::SECTIONS`) o desde la app.

## Tests

`packs/minna/test/`: parser (con una lección de ejemplo en `test/fixtures/files/guide`),
lecturas, importador (idempotencia, no pisar lo editado), helper de furigana y
controladores.
