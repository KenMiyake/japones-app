# 6. Cómo leer cualquier app Rails

Lo aprendido con esta app sirve para orientarse en cualquier otra, por ejemplo en el trabajo.
Este es un recorrido en orden, del arranque a la request, con la pregunta que responde cada
paso y el comando que la contesta.

## 6.1 La ruta de lectura

```mermaid
flowchart TB
    G["1. Gemfile y Gemfile.lock<br/>¿con qué está hecha?"] --> A["2. config/application.rb y environments<br/>¿qué frameworks, qué zona, qué opciones?"]
    A --> I["3. config/initializers y gemas con Railtie<br/>¿qué se prepara al arrancar?"]
    I --> R["4. Rutas: bin/rails routes<br/>¿qué sabe hacer la app?"]
    R --> S["5. db/schema.rb<br/>¿qué guarda y cómo se relaciona?"]
    S --> M["6. Modelos<br/>asociaciones, validaciones, callbacks, scopes"]
    M --> C["7. Un controlador y su vista<br/>sigue una request concreta"]
    C --> X["8. Lo transversal<br/>ApplicationController, concerns, middleware, jobs"]
    X --> T["9. Los tests<br/>¿qué comportamiento se considera correcto?"]
```

| Paso | Mira | Pregunta | Comando |
|---|---|---|---|
| 1 | `Gemfile` | ¿Hotwire o React? ¿Devise para usuarios? ¿Sidekiq para trabajos? ¿Pundit para permisos? | `bundle list` |
| 2 | `config/application.rb`, `config/environments/*` | ¿Qué frameworks se cargan? ¿Hay API (`api_only`)? ¿Qué cambia en producción? | `bin/rails about` |
| 3 | `config/initializers/`, y en apps modulares `packs/*/config/initializers` o `engines/` | ¿Qué registros, clientes externos o *monkey patches* hay? | `bin/rails runner 'puts Rails.application.initializers.map(&:name)'` |
| 4 | `config/routes.rb` | Los recursos son el **mapa funcional** de la app | `bin/rails routes`, `bin/rails routes -g review` |
| 5 | `db/schema.rb` | Las tablas y sus claves foráneas son el **modelo de datos real** | `bin/rails db:schema:dump` |
| 6 | `app/models` | Las reglas de negocio y los efectos ocultos (callbacks) | `grep -rn "after_\|before_" app/models` |
| 7 | Un controlador y sus vistas | El camino completo de una pantalla | El log de una request |
| 8 | `ApplicationController`, `app/controllers/concerns`, `app/jobs` | Autenticación, permisos, idioma, trabajos en segundo plano | `bin/rails middleware` |
| 9 | `test/` o `spec/` | La especificación ejecutable | `bin/rails test` o `bundle exec rspec` |

## 6.2 Seguir una request concreta

La forma más rápida de entender una pantalla es **seguir una request**:

1. Abre la pantalla y mira el log: `Processing by XController#accion`.
2. Abre el controlador y la acción. Anota los `before_action` heredados, que a menudo están
   en `ApplicationController`.
3. Sigue las llamadas a modelos y servicios.
4. Abre la plantilla de la acción (`app/views/x/accion.html.erb`), sus partials y sus
   componentes.
5. En el navegador (F12 → Red), mira qué pide Turbo y qué responde el servidor.

```text
Started POST "/review/answers" for 172.18.0.1
Processing by Srs::ReviewAnswersController#create as TURBO_STREAM
  Parameters: {"card_id" => "42", "rating" => "good", "return_to" => "/review"}
  Srs::Card Load (0.3ms)  SELECT "srs_cards".* FROM "srs_cards" WHERE "srs_cards"."id" = 42
  TRANSACTION (0.1ms)  BEGIN
  Srs::Review Create (0.6ms)  INSERT INTO "srs_reviews" …
  Srs::Card Update (0.4ms)  UPDATE "srs_cards" SET …
  TRANSACTION (0.5ms)  COMMIT
Redirected to http://localhost:3100/review
Completed 303 See Other in 18ms (ActiveRecord: 2.1ms (4 queries, 0 cached))
```

Este log tiene toda la historia: el controlador, los parámetros, la transacción con sus dos
escrituras y la redirección. `as TURBO_STREAM` indica que Turbo envió el formulario.

## 6.3 Dónde buscar cada cosa

| Busco… | En una app Rails estándar | En esta app (con packs) |
|---|---|---|
| Una clase `Foo::Bar` | `app/*/foo/bar.rb` | `packs/*/app/*/foo/bar.rb` |
| La pantalla de `/kanjis/食` | `bin/rails routes -g kanji` → controlador → vista | Igual. El controlador está en `packs/kanji_study/app/controllers/kanji_study/` |
| Un texto que aparece en pantalla | `grep -rn "texto" app/views config/locales` | Añade `packs/*/app/views` y `packs/*/config/locales` |
| Qué pasa al guardar un modelo | Los callbacks del modelo y sus concerns | Igual, y el servicio al que llaman (`CardSync`) |
| Un comportamiento en el navegador | `app/javascript/controllers/*_controller.js` (Stimulus) o `app/javascript/components` (React) | `app/javascript/controllers/`, compartidos por todos los packs |
| Una tarea programada o manual | `lib/tasks/*.rake`, `app/jobs` | `packs/*/lib/tasks/*.rake` |

## 6.4 Lo que cambia entre apps (y lo que no)

| Siempre igual (es Rails) | Cambia según la app |
|---|---|
| El arranque: Bundler, Railties, initializers, Zeitwerk | El frontend: Hotwire, React, Vue, o una API sin vistas |
| Rack y la pila de middleware | La autenticación: Devise, `has_secure_password`, OAuth |
| El router y las 7 acciones REST | Los permisos: Pundit, CanCanCan |
| El ciclo del controlador: callbacks, params, render o redirect | Los trabajos en segundo plano: Solid Queue, Sidekiq |
| Active Record: relaciones perezosas, transacciones, migraciones | La caché: Solid Cache, Redis, Memcached |
| Action View: layouts, partials, escapado | Cómo se organiza el dominio: modelos gordos, servicios, packs, engines |
| La convención de nombres | Los tests: Minitest o RSpec; fixtures o FactoryBot |

Con la columna de la izquierda dominada, una app nueva es solo conocer las elecciones de la
columna derecha. Esas elecciones se leen en el `Gemfile` (paso 1).

## 6.5 Ejercicios con esta app

1. **Arranque.** Pon un `puts "registrando"` en
   `packs/kanji_study/config/initializers/plan_week_sections.rb`. Arranca en desarrollo, cambia
   un modelo y recarga una página: ¿cuántas veces sale? ¿Por qué? (Pista: `to_prepare`.)
2. **Middleware.** Corre `bin/rails middleware` y busca en el
   [capítulo 2](02-request.md#23-el-middleware-una-cadena-de-capas) qué hace cada capa.
3. **Router.** `bin/rails routes -g lesson`: ¿qué controlador atiende `POST
   /lessons/L05/completion`? ¿Por qué es un recurso aparte y no una acción `complete`?
4. **N+1.** Abre una lección con el log a la vista y cuenta las consultas. Encuentra una que se
   repita con distinto `id` y piensa qué `includes` la evitaría.
5. **Transacción.** En la consola, haz que `Srs::Scheduler#review!` falle después del `INSERT`
   (por ejemplo, con un `raise` temporal) y comprueba que no queda ningún repaso guardado.
6. **Turbo.** Con F12 → Red, marca un kanji como sabido y mira la respuesta: ¿es HTML o
   `turbo-stream`? Desactiva JavaScript y repite: ¿qué responde ahora el servidor?

Volver al [índice de la serie](README.md).
