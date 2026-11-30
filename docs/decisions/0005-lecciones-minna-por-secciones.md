# 0005. Lecciones de Minna armadas por secciones e importadas de la guía

- **Estado:** aceptada
- **Fecha:** 2026-11-29

## Contexto

La guía de *Minna no Nihongo I* vive en otro repositorio (Material-Japones): una lección
por archivo Markdown, con 15 secciones fijas. Queremos estudiar cada lección dentro de la
app y que lo que se hace en ella (vocabulario, kanji, y más adelante tarjetas, ejercicios
o audio) quede registrado en los packs que ya existen, sobre todo en `kanji_study`.

Dos requisitos marcan el diseño:

1. **Extensible.** Hoy se importan kanji, vocabulario y checklist; mañana vendrán tarjetas,
   gramática, ejercicios con audio. Agregar una sección no debería tocar las demás.
2. **Sin duplicar el avance.** El vocabulario y los kanji de una lección son los mismos
   que se repasan en `kanji_study`, no copias.

Se descartó el principio anterior de "el contenido vive solo en la guía y nada se escribe
dos veces": la guía es el punto de partida, y desde la importación la app es editable.

## Decisión

Un pack nuevo, `minna`, que depende de `core` (Lesson) y de `kanji_study`.

- **Secciones con `delegated_type`.** `Minna::LessonSection` (lección, clave, título,
  posición) apunta a su contenido (`sectionable`): `KanjiSection`, `VocabularySection`,
  `ChecklistSection`, cada uno con su tabla y sus entradas. Un tipo nuevo es un modelo,
  su partial (`minna/<tipo>s/_<tipo>`) y su nombre en `LessonSection::TYPES`.
- **El vocabulario son `KanjiStudy::Word`.** Cada entrada guarda lo que dice la guía
  (término, lectura, significado, nota) y, si tiene lectura, se enlaza con su palabra.
  Las palabras se enlazan solas con sus kanji, así que el avance queda en `kanji_study`.
- **Los kanji se enlazan, no se crean.** La entrada de kanji guarda la fila de la guía y
  se enlaza con el `KanjiStudy::Kanji` si existe. El importador completa en el kanji lo
  que está vacío (lección, significado, lecturas).
- **Importación re-ejecutable y no destructiva** (`bin/rails minna:import`), como los
  seeds: crea lo que falta y nunca pisa lo editado ni las casillas marcadas.

## Consecuencias

- Una lección nueva escrita en la guía llega con volver a correr la importación.
- Lo que el importador no sabe deducir (lecturas de verbos cuyo kanji no está en la app,
  palabras con letras latinas) queda marcado "sin lectura" y se completa en la app.
- Si se edita una entrada en la app y luego cambia la guía, el cambio de la guía no llega:
  es el precio de no pisar lo editado.
- Las tarjetas dentro de la lección (siguiente fase) serán otra sección que reutiliza las
  `Srs::Card` de los kanji y palabras de la lección, no tarjetas nuevas.
