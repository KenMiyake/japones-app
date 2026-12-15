# Desarrollo: levantar el proyecto, calidad y datos

Cómo programar en la app (modo desarrollo, puerto 3000). Para estudiar, ver
[Usar la app a diario](uso-local.md) (puerto 3100).

## Levantar el proyecto con Docker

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

Crea la imagen `web` a partir de [`Dockerfile.dev`](../Dockerfile.dev): Ruby 4.0, las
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
  nativo de Tailwind no funciona. [`bin/tailwind-watch`](../bin/tailwind-watch) revisa los
  archivos cada segundo cuando `TAILWIND_POLL=1` (definido en `docker-compose.yml`).
- `Dockerfile` es la imagen de **producción** (la generó Rails); `Dockerfile.dev` es la de
  desarrollo.

## Calidad y CI

`bin/ci` corre todo lo que revisa el proyecto, y GitHub Actions
([`.github/workflows/ci.yml`](../.github/workflows/ci.yml)) lo mismo en cada push y pull request:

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
`../../repo-estudio-japones/Material-Japones`; otra ruta con `MINNA_GUIDE_DIR`). Igual que el
seed, se puede volver a correr cuando haya lecciones nuevas: no duplica ni pisa lo editado.
Detalle en el [README del pack](../packs/minna/README.md#importar-la-guía).

`kanji_study:import` completa los kanji con `kanji/anki/kanji.txt` (clave, palabra ancla,
frase de ejemplo) y crea las familias de kanji que se confunden de `kanji/metodo.md` §5. Detalle en el
[README de kanji_study](../packs/kanji_study/README.md#completar-con-la-guía).

