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

## Decisiones de Ken (6 de diciembre)

- **Inicio:** muestra el avance del libro («llevas un x % de Minna no Nihongo I»; lo mismo con
  cada libro que se añada) y funciona como acceso rápido a lo que toca hoy en la lección en
  curso: su repaso, lo que falta de sus kanji y vocabulario, sus tarjetas y su checklist.
- **La lección es la unidad en la interfaz:** la barra superior dice «L05», no «S2»; las semanas
  pasan a ser fechas dentro del plan.

## Qué queda por definir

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
