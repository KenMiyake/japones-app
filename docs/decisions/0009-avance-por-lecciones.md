# 0009. El avance se organiza por lecciones

- **Estado:** aceptada como directriz (el diseño concreto está por definir)
- **Fecha:** 2026-12-02

## Contexto

Hoy el avance se organiza por **semanas**: un plan de 8 semanas (S1–S8). Cada kanji tiene su
semana, el inicio muestra la semana en curso, el cupo diario de kanji nuevos sigue el orden del
plan (`new_rank` = semana y posición, ver `KanjiStudy::CardSync`) y lo que se puede desplazar es
el plan (PR #1).

Pero el estudio real sigue *Minna no Nihongo*: lo que se avanza son **lecciones**. Las semanas
son solo el ritmo con que se reparten.

## Decisión (de Ken)

**El avance principal se organiza por lecciones, no por semanas.** Las semanas pasan a ser, como
mucho, un calendario o un ritmo que se apoya en las lecciones.

## Qué hay que definir

El equipo de agentes prepara una propuesta con 2–3 opciones y Ken decide. Debe responder:

- **Progreso:** cómo se mide y se ve el avance de una lección (kanji, vocabulario, tarjetas,
  checklist) y cuándo se considera «hecha».
- **Inicio:** si muestra la lección en curso en lugar de la semana en curso.
- **Cola de repaso:** si el orden de los kanji nuevos (`new_rank`) y el cupo diario siguen el
  orden de las lecciones en vez del de las semanas, y cómo se migran las tarjetas sin perder
  historial.
- **Plan:** qué papel tienen las semanas (calendario, metas por fecha o ninguno) y qué queda de
  «desplazar el plan» (PR #1).
- **Lecciones sin guía:** cuando se acaben las lecciones de la guía, se escribirán en la app
  (backlog).

## Consecuencias

- Los desarrollos en curso (PRs #1–#5) se terminan tal como están. La directriz se aplica en lo
  que sigue.
- PR #1 (desplazar el plan por día) sigue siendo útil mientras las semanas sigan siendo el
  calendario, pero su peso puede bajar cuando se aplique esta directriz.
