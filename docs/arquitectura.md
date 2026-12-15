# Arquitectura: stack y estructura

Con qué está hecha la app y cómo se organiza el código. Las decisiones que llevaron aquí están
en los [ADR](decisions/README.md).

## Stack

- Ruby 4.0 · Rails 8.1 · PostgreSQL 18
- Hotwire (Turbo + Stimulus) con importmap, sin build de JavaScript
- Tailwind CSS 4 (`tailwindcss-rails`)
- Código organizado en packs por dominio (`packs-rails`)
- Componentes de UI con ViewComponent ([`app/components`](../app/components/README.md))
- Minitest
- Docker Compose para desarrollo

## Estructura

```
packs/
  core/          lecciones de Minna y semanas del plan
  kanji_study/   kanji, lecturas, palabras, piezas, familias de kanji que se confunden, kanji sabidos
  srs/           repetición espaciada: tarjetas, repasos y el algoritmo FSRS
  minna/         lecciones de Minna por secciones, importadas de la guía
app/             layout, estilos y lo transversal
app/components/  componentes de UI reutilizables (ViewComponent)
sorbet/          configuración de Sorbet y RBI generados por Tapioca
.github/         CI en GitHub Actions
docs/            documentación: ver el índice del README
```

Cada pack tiene su propio README: [`core`](../packs/core/README.md), [`srs`](../packs/srs/README.md),
[`kanji_study`](../packs/kanji_study/README.md), [`minna`](../packs/minna/README.md).

Cada pack tiene su propio `app/`, `config/routes/`, `config/locales/` y `test/`. Rails
carga sus carpetas como si fueran parte de `app/`, y `bin/rails test` corre también sus
tests.

`core` no depende de ningún dominio. Para que la página de una semana muestre los kanji,
`kanji_study` registra una sección en el punto de extensión `PlanWeekSections`
(`packs/kanji_study/config/initializers/plan_week_sections.rb`). Un pack nuevo (gramática)
agregaría la suya igual, sin tocar `core`.

> Si creas una carpeta nueva dentro de un pack (por ejemplo `app/helpers`), reinicia el
> servidor: Rails registra las carpetas de autocarga al arrancar.

