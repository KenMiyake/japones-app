# Tailwind vs. Bootstrap 5 + SCSS


La app usa Tailwind (ver ADR 0002). Para no perder la práctica del stack del trabajo,
aquí se anota cómo se haría cada componente con Bootstrap 5 + SCSS.

## Barra de navegación

**Tailwind** (`app/views/layouts/application.html.erb`): las clases describen el estilo
directamente en el HTML.

```erb
<header class="border-b border-stone-200 bg-white print:hidden">
  <nav class="mx-auto flex max-w-6xl items-center gap-6 px-5 py-3">
    <%= link_to root_path, class: "flex items-baseline gap-2" do %>
      <span class="font-kanji text-2xl">漢字</span>
      <span class="font-medium">Japonés</span>
    <% end %>
  </nav>
</header>
```

**Bootstrap 5 + SCSS**: se usa el componente `navbar` y se ajusta con variables y una
clase propia.

```erb
<nav class="navbar navbar-light bg-white border-bottom d-print-none">
  <div class="container">
    <%= link_to root_path, class: "navbar-brand" do %>
      <span class="kanji">漢字</span> Japonés
    <% end %>
  </div>
</nav>
```

```scss
// app/assets/stylesheets/_variables.scss — antes de importar Bootstrap
$font-family-sans-serif: "Noto Sans JP", system-ui, sans-serif;
$font-kanji: "Noto Serif JP", serif;

// app/assets/stylesheets/components/_kanji.scss
.kanji {
  font-family: $font-kanji;
  font-size: 1.5rem;
}
```

Diferencias:

- **Tema:** en Tailwind la fuente se define en `@theme` (CSS) y genera la utilidad
  `font-kanji`; en Bootstrap se sobrescriben variables SCSS *antes* de importar Bootstrap.
- **Impresión:** `print:hidden` (variante de Tailwind) ↔ `d-print-none` (utilidad de Bootstrap).
- **Contenedor:** `mx-auto max-w-6xl px-5` ↔ `.container`, que trae anchos fijos por breakpoint.

## Insignia (badge) con variantes de color

**Tailwind** (hoy en [`Ui::BadgeComponent`](../../app/components/ui/badge_component.rb), antes en
un helper): como las listas de clases son largas, se extraen a un solo lugar y cada variante
es un conjunto de clases. El ejemplo muestra la versión con helper, la más corta.

```ruby
BADGE_TONES = {
  warning: "bg-amber-50 text-amber-800 ring-amber-300",
  info:    "bg-sky-50 text-sky-800 ring-sky-300"
}.freeze

def badge(text, tone: :neutral)
  tag.span(text, class: [
    "inline-flex items-center rounded-full px-2 py-0.5 text-xs font-medium ring-1 ring-inset",
    BADGE_TONES.fetch(tone)
  ])
end
```

```erb
<%= badge "provisional", tone: :warning %>
```

**Bootstrap 5 + SCSS**: el componente ya existe; las variantes salen del mapa
`$theme-colors`, y un estilo propio se arma con un mixin que recorre ese mapa.

```erb
<span class="badge rounded-pill text-bg-warning">provisional</span>
```

```scss
// Variante "suave" propia, generada para todos los colores del tema
@each $name, $color in $theme-colors {
  .badge-soft-#{$name} {
    background-color: tint-color($color, 90%);
    color: shade-color($color, 40%);
    border: 1px solid tint-color($color, 50%);
  }
}
```

Diferencias:

- **Dónde vive la variante:** en Tailwind es un hash de Ruby que elige clases; en
  Bootstrap es CSS generado con `@each` sobre un mapa de SCSS.
- **Reutilización:** en Tailwind se reutiliza con componentes, helpers o partials (Ruby); en Bootstrap,
  con clases semánticas (`.badge-soft-warning`) y mixins (SCSS).
- **CSS resultante:** Tailwind solo incluye las clases que aparecen en el código; el `@each`
  de SCSS genera todas las variantes, se usen o no.

## Sidebar animado (colapsable y cajón en móvil)

**Tailwind + Stimulus** (`app/views/layouts/_sidebar.html.erb`,
`app/javascript/controllers/sidebar_controller.js`): el estado vive en atributos del
`<body>` (`data-collapsed`, `data-open`) y cada elemento reacciona con variantes de grupo.
El JS solo cambia atributos; la animación es CSS.

```erb
<body class="group/sidebar" data-controller="sidebar" <%= "data-collapsed" if sidebar_collapsed? %>>
  <aside class="w-sidebar transition-[width,translate] duration-300
                max-lg:-translate-x-full max-lg:group-data-open/sidebar:translate-x-0
                lg:group-data-collapsed/sidebar:w-sidebar-collapsed">
```

```js
toggleCollapsed() {
  const collapsed = !this.element.hasAttribute("data-collapsed")
  this.element.toggleAttribute("data-collapsed", collapsed)
  document.cookie = `sidebar_collapsed=${collapsed ? 1 : 0}; path=/`
}
```

**Bootstrap 5 + SCSS**: el cajón móvil ya existe (`offcanvas`, con su propio JS); el
colapso en escritorio no, así que se escribe en SCSS con una clase en el `<body>`.

```erb
<aside class="offcanvas-lg offcanvas-start sidebar" id="sidebar">
  <div class="offcanvas-body">…</div>
</aside>
<button class="btn d-lg-none" data-bs-toggle="offcanvas" data-bs-target="#sidebar">☰</button>
```

```scss
.sidebar {
  width: $sidebar-width;
  transition: width .3s ease-out;
  .label { transition: opacity .2s; }

  body.sidebar-collapsed & {
    width: $sidebar-collapsed-width;
    .label { opacity: 0; }
  }
  @media (prefers-reduced-motion: reduce) { transition: none; }
}
```

Diferencias:

- **Móvil:** Bootstrap trae `offcanvas` listo (backdrop, Esc, foco); en Tailwind se arma
  a mano con un controlador de Stimulus de pocas líneas.
- **Estado:** en ambos casos conviene un atributo o clase en el `<body>` guardado en una
  cookie, para que el servidor renderice el estado correcto y no haya parpadeo con Turbo.
- **Movimiento reducido:** `motion-reduce:transition-none` ↔ `@media (prefers-reduced-motion)`.
