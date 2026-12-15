# 6. La filosofía y las convenciones de Rails

## 6.1 Qué es Rails y de dónde viene

Ruby on Rails es un **framework web** escrito en Ruby. David Heinemeier Hansson (DHH) lo
extrajo en 2004 del código de Basecamp, una aplicación real, y no lo diseñó en abstracto. Eso
explica su carácter: resuelve los problemas de una app web típica y da por hechas las
decisiones comunes.

Su filosofía está escrita en *The Rails Doctrine*. Las ideas que más se notan al programar:

| Principio | Qué significa | Ejemplo |
|---|---|---|
| **Convención sobre configuración** | Si sigues los nombres esperados, no hay que configurar nada | `Kanji` usa la tabla `kanjis` sin decirlo |
| **DRY** (*Don't Repeat Yourself*, Hunt y Thomas, *The Pragmatic Programmer*, 1999) | Cada dato o regla, en un solo sitio | Las columnas viven en el esquema, no se repiten en el modelo |
| ***Omakase*** («lo que elija el chef») | Rails trae elegido un stack completo | Minitest, Hotwire, Propshaft, importmap, Solid Queue |
| **Programas integrados** | Un monolito bien hecho antes que muchos servicios | Esta app: un proceso, una base y packs por dominio |
| **Felicidad del programador** | Heredada de Ruby: código breve y legible | `3.days.ago`, `validates :x, presence: true` |

## 6.2 La estructura de carpetas

```
app/
  models/            # Active Record: una clase por tabla, y objetos de dominio
  controllers/       # una clase por recurso
  views/             # una carpeta por controlador, un archivo por acción
    layouts/         # el marco común
  helpers/           # métodos para las vistas
  components/        # ViewComponent (no viene por defecto; esta app lo usa)
  javascript/        # controladores de Stimulus
  assets/            # CSS e imágenes
  jobs/, mailers/    # trabajos en segundo plano, correo
config/
  routes.rb          # las URLs
  database.yml       # la conexión a la base
  environments/      # development.rb, production.rb, test.rb
  initializers/      # código que corre al arrancar
  locales/           # textos traducibles
db/
  migrate/           # la historia del esquema
  schema.rb          # el esquema actual (generado)
  seeds.rb           # datos iniciales
lib/tasks/           # tareas de Rake propias
test/                # tests
bin/                 # rails, dev, setup… (ejecutables)
Gemfile              # dependencias
```

**En esta app** hay además `packs/`. Cada pack repite esta estructura para su dominio
(`packs/srs/app/models`, `packs/srs/config/routes`…) y Rails la trata como si fuera `app/`
([Por dentro, capítulo 1](../por-dentro/01-arranque.md#15-railsapplicationinitialize-los-initializers)).

## 6.3 Las convenciones de nombres

Esta tabla es la llave para orientarse en cualquier app Rails:

| Cosa | Convención | Ejemplo en esta app |
|---|---|---|
| Modelo | Singular, `CamelCase` | `PlanWeek`, `KanjiStudy::Kanji` |
| Tabla | Plural, `snake_case` | `plan_weeks`, `kanjis` |
| Archivo del modelo | Singular, `snake_case` | `plan_week.rb` |
| Clave foránea | `singular_id` | `plan_week_id`, `lesson_id` |
| Tabla intermedia | Los dos nombres | `kanji_components`, `word_kanjis` |
| Polimórfica | `nombre_type` y `nombre_id` | `reviewable_type`, `reviewable_id` |
| Fechas automáticas | `created_at`, `updated_at` | En todas las tablas |
| Controlador | Plural + `Controller` | `PlanWeeksController` → `plan_weeks_controller.rb` |
| Vistas | `app/views/<controlador>/<acción>.html.erb` | `plan_weeks/show.html.erb` |
| Partial | Empieza por `_` | `layouts/_sidebar.html.erb` |
| Helper de ruta | `recurso_path` y `recurso_url` | `plan_week_path(semana)`, `review_path` |
| Predicado booleano en la tabla | Nombre en participio o adjetivo | `provisional`, `taught` |
| Fecha de un evento | `…_at` (hora) y `…_on` (día) | `completed_at`, `starts_on`, `marked_on` |
| Namespace | Módulo = carpeta | `Srs::Card` → `srs/card.rb` |

El plural y el singular salen del **inflector** de Active Support (`"kanji".pluralize` →
`"kanjis"`). Las excepciones se configuran en `config/initializers/inflections.rb`.

## 6.4 Los comandos de cada día

```sh
bin/rails server            # el servidor (aquí: docker compose up)
bin/rails console           # Ruby con la app cargada
bin/rails routes            # todas las rutas
bin/rails db:migrate        # aplicar migraciones
bin/rails test              # tests
bin/rails generate model Lesson number:integer title:string   # generadores
bin/rails runner 'puts Lesson.count'   # un script con la app cargada
```

**Los generadores** (`rails generate`) crean archivos con la estructura correcta: el modelo, su
migración y su test. Son útiles para aprender la forma esperada, y se pueden personalizar.

## 6.5 Entornos

Rails corre en uno de tres entornos, según `RAILS_ENV`:

| Entorno | Para qué | Rasgos |
|---|---|---|
| `development` | Programar | Recarga el código al cambiar, muestra errores detallados, no cachea |
| `test` | Los tests | Base aparte que se limpia, sin efectos externos |
| `production` | Usar | Carga todo al arrancar, cachea, oculta los errores, fuerza HTTPS |

Cada uno tiene su archivo en `config/environments/` y su base en `config/database.yml`. **En esta
app**, el modo de uso diario (puerto 3100) es `production` en tu propia máquina, con su base
propia ([uso local](../uso-local.md)).

## 6.6 Credenciales y secretos

Lo secreto (claves de API, `secret_key_base`) va cifrado en `config/credentials.yml.enc`. La
llave es `config/master.key`, que **nunca** se sube a git. En producción llega como variable de
entorno (`RAILS_MASTER_KEY`, en el `.env` de esta app).

```sh
bin/rails credentials:edit    # abre las credenciales descifradas en el editor
```

## 6.7 Gemas y Bundler

Una **gema** es una biblioteca de Ruby. El `Gemfile` declara las que usa la app, y
`Gemfile.lock` fija sus versiones exactas:

```ruby
gem "rails", "~> 8.1.4", ">= 8.1.4.1"   # ~> 8.1.4: 8.1.x desde la 8.1.4, nunca la 8.2
                                       #   (~> 8.1 sería «cualquier 8.x desde la 8.1»)
gem "fsrs_ruby", "1.0.0"      # versión exacta
group :development, :test do
  gem "rubocop-rails-omakase", require: false
end
```

```sh
bundle install       # instala según el lock
bundle update gema   # actualiza una gema y el lock
bundle exec cmd      # ejecuta cmd con las versiones del lock
```

## Ejercicios

1. Sin abrir el código, ¿dónde esperarías encontrar la vista de `GET /plan_weeks`? Compruébalo.
2. Si existiera un modelo `ReviewSession`, ¿cómo se llamarían su tabla, su archivo, su
   controlador y su helper de ruta para una sesión?
3. En `rails console`: `"confusable_group".camelize`, `"KanjiStudy::Kanji".underscore`,
   `"person".pluralize`.
4. `bin/rails routes -g plan`: identifica cada ruta con su controlador y su acción.

Siguiente: [7. Modelos: Active Record](07-modelos.md).
