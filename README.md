# japones-app

## De qué va

Una app web para **preparar el contenido de kanji** de un curso de japonés basado en
*Minna no Nihongo I*. El estudio sigue un plan de 8 semanas (S1–S8, noviembre de 2026 a
enero de 2027) que reactiva 4–5 kanji por día, y el cuello de botella es escribir ese
contenido a tiempo. La app ayuda con eso:

- **Organiza los 196 kanji del plan** por semana y por lección del libro.
- **Guarda todo lo que hace falta para estudiar cada kanji:** significado, lecturas on/kun,
  piezas que lo componen, mnemotecnia y palabras de ejemplo.
- **Agrupa en familias los kanji que se confunden** (人/入, 待/持/特) para practicarlos juntos.
- **Registra qué kanji ya sabes.**
- **Muestra qué falta completar.**
- **Repasa con repetición espaciada (FSRS)** y sigue el avance **por lecciones** del libro.

Es de uso personal (sin usuarios ni login).

## Usar la app

Para estudiar se usa el **modo producción** en **<http://localhost:3100>**. Responde en unos
0,1 s por página; el modo desarrollo del puerto 3000 tarda ~2 s y es solo para programar.
Detalles en [`docs/uso-local.md`](docs/uso-local.md).

### Arrancar

**La primera vez:**

1. Abre Docker Desktop y espera a *Engine running*.
2. Crea `.env` con la clave de la app. Git no lo sube.

   ```sh
   echo "RAILS_MASTER_KEY=$(cat config/master.key)" > .env
   ```

3. Arranca la app: `docker compose up -d app`. La primera vez construye la imagen en unos
   minutos.

**Cada día:** abre <http://localhost:3100>. La app queda encendida y vuelve sola al abrir
Docker. Si no responde: `docker compose up -d app`.

### Estudiar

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

### Mantener

| Para… | Corre |
|---|---|
| Ver los cambios nuevos tras un `git pull` | `docker compose up -d --build app` (las migraciones se aplican solas) |
| Hacer una copia de seguridad de tu estudio | `docker compose exec -T db pg_dump -U postgres -Fc japones_app_production > copia.dump` |
| Importar lecciones nuevas de la guía | `docker compose run --rm app bin/rails minna:import kanji_study:import` |
| Parar la app | `docker compose stop app` |

Tus datos de estudio viven en la base `japones_app_production`, separada de la de desarrollo:
lo que se prueba en el puerto 3000 no los toca.

## Levantar el proyecto con Docker (desarrollo)

Esta sección es para programar (puerto 3000). Para estudiar, ver [Usar la app](#usar-la-app).
Solo necesitas **Docker**: Ruby, Rails y PostgreSQL corren dentro de contenedores.

### Requisitos

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) instalado y abierto (la
  ballena debe decir *Engine running*). En Windows, elige la versión **AMD64** salvo que tu
  equipo sea ARM, y deja activado WSL 2.
- Git.
- El puerto **3000** libre.

### Paso a paso (la primera vez)

**1. Clonar el repositorio**

```sh
git clone https://github.com/KenMiyake/japones-app.git
cd japones-app
```

**2. Construir la imagen de la app**

```sh
docker compose build
```

Crea la imagen `web` a partir de [`Dockerfile.dev`](Dockerfile.dev): Ruby 4.0, las
dependencias de compilación y las gemas del `Gemfile`. La primera vez tarda unos minutos;
las siguientes usa la caché.

**3. Crear la base de datos con los datos iniciales**

```sh
docker compose run --rm web bin/rails db:prepare
```

Levanta PostgreSQL (servicio `db`), espera a que esté listo, crea las bases de desarrollo y
test, aplica las migraciones y, como la base es nueva, **carga los datos iniciales**: las
lecciones L01–L25, las semanas S1–S8, los 196 kanji del plan y las 22 familias de kanji que se confunden
(con sus 8 kanji de referencia). Al final imprime un resumen de lo creado. `run --rm` usa un
contenedor temporal que se borra al terminar.

> Si la base ya existía, `db:prepare` solo aplica migraciones. Para volver a cargar los
> datos iniciales: `docker compose run --rm web bin/rails db:seed` (no duplica ni sobrescribe
> nada).

**4. Levantar la app**

```sh
docker compose up
```

Arranca PostgreSQL, el servidor web y el recompilador de Tailwind. Cuando veas
`Listening on http://0.0.0.0:3000`, abre **<http://localhost:3000>**.

Para dejarla corriendo en segundo plano: `docker compose up -d` (y `docker compose logs -f web`
para ver los logs).

**5. Detener**

```sh
docker compose down
```

Detiene y borra los contenedores. **Los datos se conservan** en el volumen `pg_data`.

### El día a día

```sh
docker compose up        # levantar (Ctrl+C para detener)
```

No hace falta repetir los pasos 2 y 3, salvo en estos casos:

| Si… | Corre |
|---|---|
| Alguien agregó una migración (después de un `git pull`) | `docker compose run --rm web bin/rails db:migrate` |
| Cambió el `Gemfile` | `docker compose run --rm web bundle install` y `docker compose build` |
| Cambió `.ruby-version` (otra versión de Ruby) | `docker compose build` y `docker compose up -d` |
| Cambiaste modelos, asociaciones o rutas | `docker compose run --rm web bin/tapioca dsl` (si no, el CI avisa) |
| Quieres empezar de cero (borra **todos** tus datos) | `docker compose run --rm web bin/rails db:reset` |

### Comandos útiles

```sh
docker compose run --rm web bin/rails test       # tests (app + packs)
docker compose run --rm web bin/rubocop          # estilo
docker compose run --rm web bundle exec srb tc   # tipos (Sorbet)
docker compose run --rm web bin/brakeman         # seguridad
docker compose run --rm web bin/ci               # todo lo anterior, como el CI de GitHub
docker compose run --rm web bin/rails minna:import kanji_study:import  # importar la guía (lecciones, kanji, grupos)
docker compose run --rm web bin/rails console    # consola de Rails
docker compose run --rm web bin/rails routes     # rutas
docker compose restart web                       # reiniciar solo la app
```

### Problemas frecuentes

| Síntoma | Qué hacer |
|---|---|
| `Cannot connect to the Docker daemon` o `docker` no responde | Abre Docker Desktop y espera a *Engine running*. Si sigue colgado: ciérralo, corre `wsl --shutdown` (Windows) y ábrelo otra vez. |
| `port is already allocated` (3000) | Otro programa usa el puerto. Ciérralo o cambia `"3000:3000"` por `"3001:3000"` en `docker-compose.yml`. |
| `A server is already running` | Ya está resuelto en `docker-compose.yml`; si aparece, `docker compose down` y `docker compose up`. |
| Cambié una vista y el estilo nuevo no aparece | Espera un segundo y recarga: Tailwind recompila por polling. Si no, `docker compose restart web`. |
| Creé una carpeta nueva en un pack y Rails no la encuentra | `docker compose restart web` (Rails registra las carpetas al arrancar). |
| `bin/rails: not found` o errores raros en scripts en Windows | Los archivos quedaron con saltos de línea CRLF: `git config core.autocrlf false` y vuelve a clonar. |

### Notas del entorno

- Los datos de PostgreSQL viven en un volumen de Docker (`pg_data`), fuera de la carpeta
  del proyecto, para que una sincronización como OneDrive no los toque.
- En Windows, Docker no avisa al contenedor cuando cambia un archivo, así que el watcher
  nativo de Tailwind no funciona. [`bin/tailwind-watch`](bin/tailwind-watch) revisa los
  archivos cada segundo cuando `TAILWIND_POLL=1` (definido en `docker-compose.yml`).
- `Dockerfile` es la imagen de **producción** (la generó Rails); `Dockerfile.dev` es la de
  desarrollo.

## Funcionalidades

| Sección | Qué permite |
|---|---|
| Inicio | El repaso de hoy, la lección que toca con sus accesos y el avance de Minna no Nihongo I (lecciones hechas / 25). La primera vez arranca un **tutorial guiado** (se puede volver a ver desde el menú 私); sus textos están en archivos de traducción, listos para otros idiomas ([cómo](docs/tutorial-e-i18n.md)). |
| 復習 Repaso | La sesión de repaso de cada día: tarjetas vencidas y 5 kanji nuevos, girar con espacio y responder con 1–4. Ver [abajo](#repaso-con-repetición-espaciada). |
| 計画 Plan | Ver las 8 semanas (la actual y las provisionales marcadas). Cada semana muestra sus kanji, sus familias de kanji que se confunden y sus lecciones. |
| 課 Lecciones | Las lecciones de Minna importadas de la guía (Material-Japones): kanji curados enlazados con sus fichas, vocabulario útil (verbos y alta frecuencia, que pasa a Palabras) y un checklist que se guarda al marcarlo. Ver [cómo importar](packs/minna/README.md#importar-la-guía). |
| 未完 Pendientes | Los kanji incompletos, filtrados por semana, lección y lo que falta, para completarlos en la misma fila (lecturas escritas como `ショク、ジキ` / `た.べる`). |
| 漢字 Kanji | Listar por semana (filtro sin recargar), ver la ficha y editar: significado, lecturas on/kun con okurigana, piezas, mnemotecnia, semana y lección. Avisa qué falta completar y si la lección no calza con la semana. |
| 言葉 Palabras | Palabras de ejemplo que se enlazan solas con sus kanji (電車 → 電, 車). Búsqueda mientras se escribe. |
| 部品 Piezas | Componentes de los kanji con tus propios nombres; se crean también desde el formulario del kanji. |
| 区別 Distinguir | Familias de kanji que se confunden (人/入, 待/持/特) con su modo de práctica: tarjeta, papel o por confirmar. |
| 既知 Sabidos | Marcar qué kanji ya sabes, uno a uno o por semana. |

Detalle de modelos, reglas, rutas y Hotwire de cada pack:
[`core`](packs/core/README.md) · [`kanji_study`](packs/kanji_study/README.md) ·
[`srs`](packs/srs/README.md) · [`minna`](packs/minna/README.md).

### Repaso con repetición espaciada

La app reemplaza a Anki: tiene su propio repaso con el algoritmo **FSRS**
([ADR 0004](docs/decisions/0004-repaso-propio-con-fsrs.md)), en **復習 Repaso** (`/review`) y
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

¿Cómo se construye una app así desde cero? Ver la
[guía paso a paso](docs/guia-rails-desde-cero.md): instalar Ruby y Rails, crear la app,
Docker, modelos, Hotwire y packs.

## Stack

- Ruby 4.0 · Rails 8.1 · PostgreSQL 18
- Hotwire (Turbo + Stimulus) con importmap, sin build de JavaScript
- Tailwind CSS 4 (`tailwindcss-rails`)
- Código organizado en packs por dominio (`packs-rails`)
- Componentes de UI con ViewComponent ([`app/components`](app/components/README.md))
- Minitest
- Docker Compose para desarrollo

## Calidad y CI

`bin/ci` corre todo lo que revisa el proyecto, y GitHub Actions
([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) lo mismo en cada push y pull request:

```sh
docker compose exec web bin/ci
```

| Paso | Herramienta |
|---|---|
| Estilo | RuboCop (`rubocop-rails-omakase`) |
| Tipos | Sorbet (`bundle exec srb tc`) |
| Seguridad | Brakeman, bundler-audit, `importmap audit` |
| Tests | Minitest, más una pasada de los seeds |

**Sorbet, en la práctica.** Cada archivo Ruby empieza con `# typed:`: `true` (se revisan
llamadas y argumentos; la mayoría) o `false` (solo que existan las constantes; tests y
helpers que Sorbet todavía no entiende). Un archivo nuevo puede empezar en `true`.

- Al cambiar modelos, rutas o asociaciones: `docker compose exec web bin/tapioca dsl`
  (regenera los RBI de Rails en `sorbet/rbi/dsl`; el CI avisa si quedaron desactualizados).
- Al agregar o actualizar gemas: `docker compose exec web bin/tapioca gem`.
- Para subir de nivel los archivos que ya lo admiten: `docker compose exec web bin/sorbet-bump`
  (usa Spoom, de los mismos autores de Tapioca: prueba cada archivo en `true` y solo lo
  deja así si Sorbet no da errores).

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
docs/decisions/  decisiones de arquitectura (ADR)
docs/backlog.md  trabajo futuro, por prioridad (integración con la guía de Minna)
docs/guia-rails-desde-cero.md   cómo construir una app así, paso a paso
docs/flujo-de-la-aplicacion.md  cómo viaja una request y cómo funciona Hotwire
docs/archivos-de-la-raiz.md     para qué sirve cada archivo de la raíz
docs/tutorial-e-i18n.md         el tutorial guiado y cómo agregar otro idioma
docs/equipo-de-agentes.md       el equipo de agentes por roles y cómo trabaja
docs/diseno/                    sistema de diseño, registro de decisiones y fundamentos de oficio
docs/informes/                  informes de cada sesión de desarrollo y estado del proyecto
docs/metodologia/               aprendizajes, costes y estado del arte del desarrollo con agentes
```

Cada pack tiene su propio README: [`core`](packs/core/README.md), [`srs`](packs/srs/README.md),
[`kanji_study`](packs/kanji_study/README.md), [`minna`](packs/minna/README.md).

Cada pack tiene su propio `app/`, `config/routes/`, `config/locales/` y `test/`. Rails
carga sus carpetas como si fueran parte de `app/`, y `bin/rails test` corre también sus
tests.

`core` no depende de ningún dominio. Para que la página de una semana muestre los kanji,
`kanji_study` registra una sección en el punto de extensión `PlanWeekSections`
(`packs/kanji_study/config/initializers/plan_week_sections.rb`). Un pack nuevo (gramática)
agregaría la suya igual, sin tocar `core`.

> Si creas una carpeta nueva dentro de un pack (por ejemplo `app/helpers`), reinicia el
> servidor: Rails registra las carpetas de autocarga al arrancar.

## Decisiones

- [0001 · Packs por dominio](docs/decisions/0001-packs-por-dominio.md)
- [0002 · Estilos con Tailwind](docs/decisions/0002-estilos-con-tailwind.md)
- [0003 · Modelo de datos de la v1](docs/decisions/0003-modelo-de-datos-v1.md)
- [0004 · Repaso propio con FSRS](docs/decisions/0004-repaso-propio-con-fsrs.md)
- [0005 · Lecciones de Minna por secciones](docs/decisions/0005-lecciones-minna-por-secciones.md)
- [0006 · Componentes con ViewComponent](docs/decisions/0006-componentes-con-viewcomponent.md)
- [0007 · Sorbet y CI en GitHub](docs/decisions/0007-sorbet-y-ci-en-github.md)
- [0008 · Web primero, extensible al móvil](docs/decisions/0008-web-primero-extensible-a-movil.md)
- [0009 · El avance se organiza por lecciones](docs/decisions/0009-avance-por-lecciones.md)

## Cargar los datos iniciales

```sh
docker compose run --rm web bin/rails db:seed
```

Carga desde `db/seeds/`:

| Archivo | Qué crea |
|---|---|
| `plan.csv` | Lecciones L01–L25 de Minna I y semanas S1–S8 (desde el lunes 23/11/2026, consecutivas) |
| `plan.csv` (columna `kanji`) | Los 196 kanji del plan, cada uno en su semana y en el orden del CSV, sin significado ni lecturas |
| (al final) | Las tarjetas de repaso: Leer y Escribir por kanji del plan y Distinguir por grupo en modo tarjeta |

El seed es **idempotente y no destructivo**: crea solo lo que falta y nunca sobrescribe lo
que ya editaste en la app. Se puede volver a correr sin problema.

Para empezar de cero: `docker compose run --rm web bin/rails db:reset` (borra todo y
vuelve a sembrar).

### Lecciones de la guía de Minna

```sh
docker compose run --rm web bin/rails minna:import kanji_study:import
```

`minna:import` importa las lecciones escritas en el repositorio Material-Japones (por defecto en
`../material japones repo/Material-Japones`; otra ruta con `MINNA_GUIDE_DIR`). Igual que el
seed, se puede volver a correr cuando haya lecciones nuevas: no duplica ni pisa lo editado.
Detalle en el [README del pack](packs/minna/README.md#importar-la-guía).

`kanji_study:import` completa los kanji con `kanji/anki/kanji.txt` (clave, palabra ancla,
frase de ejemplo) y crea las familias de kanji que se confunden de `kanji/metodo.md` §5. Detalle en el
[README de kanji_study](packs/kanji_study/README.md#completar-con-la-guía).

## Aprendizajes: Tailwind vs. Bootstrap 5 + SCSS

La app usa Tailwind (ver ADR 0002). Para no perder la práctica del stack del trabajo,
aquí se anota cómo se haría cada componente con Bootstrap 5 + SCSS.

### Barra de navegación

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

### Insignia (badge) con variantes de color

**Tailwind** (hoy en [`Ui::BadgeComponent`](app/components/ui/badge_component.rb), antes en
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

### Sidebar animado (colapsable y cajón en móvil)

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
