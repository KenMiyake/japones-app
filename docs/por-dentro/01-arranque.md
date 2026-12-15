# 1. El arranque: de `docker compose up` a «Listening on :3000»

Antes de atender la primera request, una app Rails **carga y configura todo una vez**. Al
terminar, un proceso queda esperando conexiones. Este capítulo sigue ese camino en orden,
porque casi todo lo que pasa después (por qué una clase «existe», por qué un registro de
secciones está lleno, por qué en desarrollo el código se recarga) se decide aquí.

> Lo que vale para cualquier app Rails va en el texto. Lo propio de esta app va en las notas
> «**En esta app**».

## 1.1 El panorama

```mermaid
flowchart TB
    DC["docker compose up"] --> EP["bin/docker-entrypoint<br/>(producción: db:prepare)"]
    EP --> CMD["Comando del contenedor<br/>dev: bin/dev → foreman<br/>prod: bin/thrust bin/rails server"]
    CMD --> RS["bin/rails server"]
    RS --> BOOT["config/boot.rb<br/>Bundler + Bootsnap"]
    BOOT --> APPRB["config/application.rb<br/>frameworks, gemas, configuración"]
    APPRB --> ENV["config/environment.rb<br/>Rails.application.initialize!"]
    ENV --> INIT["Initializers en orden:<br/>railties, gemas, config/initializers,<br/>initializers de los packs"]
    INIT --> PREP["to_prepare<br/>(registros que se recargan)"]
    PREP --> ROUTES["Rutas cargadas<br/>(config/routes.rb + draw de cada pack)"]
    ROUTES --> EAGER{"¿eager_load?"}
    EAGER -- "producción: sí" --> LOADALL["Carga todas las clases"]
    EAGER -- "desarrollo: no" --> LAZY["Carga cada clase<br/>la primera vez que se usa"]
    LOADALL --> PUMA["Puma escucha en el puerto<br/>con su pool de hilos"]
    LAZY --> PUMA
```

## 1.2 El contenedor y el proceso

Un **proceso** es un programa en ejecución, con su memoria propia. La app entera vive dentro
de un proceso de Ruby: el servidor Puma. Docker no cambia eso. Solo aísla el proceso en un
contenedor con su propio sistema de archivos y su propia red, y conecta un puerto de tu
máquina con uno del contenedor.

**En esta app** (`docker-compose.yml`) hay tres servicios:

| Servicio | Imagen | Proceso principal | Puerto |
|---|---|---|---|
| `db` | `postgres:18` | El servidor de PostgreSQL | interno, 5432 |
| `web` (desarrollo) | `Dockerfile.dev` | `bin/dev` → foreman → Puma y el vigilante de Tailwind | 3000 |
| `app` (uso diario) | `Dockerfile` (producción) | `bin/thrust` → Puma | 3100 → 80 |

- `depends_on: condition: service_healthy` hace que `web` espere a que PostgreSQL responda
  (`pg_isready`). Sin eso, Rails intentaría conectarse a una base que todavía no acepta
  conexiones.
- En producción, `bin/docker-entrypoint` corre `bin/rails db:prepare` antes del servidor:
  crea la base si no existe y aplica las migraciones pendientes.
- **Foreman** (`Procfile.dev`) arranca varios procesos a la vez y mezcla sus logs. En
  desarrollo son dos: Puma y `bin/tailwind-watch`, que recompila el CSS al cambiar una vista.
- **Thruster** (solo en producción) es un proxy HTTP delante de Puma. Comprime las respuestas,
  sirve los archivos estáticos con caché y habla HTTP/2. Puma queda detrás, solo para la
  lógica de Rails.

> **Teoría: la *Twelve-Factor App*** ([12factor.net](https://12factor.net), Wiggins, 2011)
> recoge principios para apps web desplegables. Esta app sigue varios:
> - la configuración llega por variables de entorno (`DB_HOST`, `RAILS_MAX_THREADS`,
>   `RAILS_MASTER_KEY`);
> - el proceso se expone por un puerto (*port binding*);
> - el proceso es *stateless*: el estado vive en PostgreSQL, no en la memoria de Puma;
> - desarrollo y producción se parecen tanto como se puede (*dev/prod parity*): la misma
>   imagen de base y la misma base de datos.

## 1.3 `config/boot.rb`: las gemas

```ruby
ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)
require "bundler/setup"   # solo las versiones del Gemfile.lock quedan disponibles
require "bootsnap/setup"  # caché de rutas de archivos y de código compilado
```

- **Bundler** fija el *load path* de Ruby a las versiones exactas de `Gemfile.lock`. Por eso
  dos máquinas con el mismo lock ejecutan las mismas versiones.
- **Bootsnap** guarda en `tmp/cache` dónde está cada archivo y el *bytecode* ya compilado.
  El segundo arranque es mucho más rápido.

**En esta app**, `boot.rb` también le dice a `bin/rails test` que busque tests en
`packs/*/test`. `packs-rails` no lo hace solo ([ADR 0001](../decisions/0001-packs-por-dominio.md)).

## 1.4 `config/application.rb`: qué es la app

```ruby
require "rails"
require "active_record/railtie"
require "action_controller/railtie"
# … (Active Storage, Action Text y Action Mailbox están comentados: esta app no los usa)
Bundler.require(*Rails.groups)   # carga las gemas del Gemfile del grupo actual

module JaponesApp
  class Application < Rails::Application
    config.load_defaults 8.1
    config.time_zone = "Santiago"
    config.i18n.default_locale = :es
  end
end
```

- Rails no es un bloque único: es un conjunto de **frameworks** (Active Record, Action Pack,
  Action View…). Cada uno se engancha a la app con un **Railtie**, una clase que declara sus
  initializers y su configuración. Una gema como `turbo-rails` o `packs-rails` también trae
  su Railtie, y por eso basta con ponerla en el Gemfile.
- `Bundler.require` hace el `require` de cada gema, y eso registra sus Railties.
- `config.load_defaults 8.1` activa los valores por defecto de esa versión de Rails.
- `config.time_zone = "Santiago"` hace que `Time.current` y `Date.current` usen esa zona.
  **En esta app** es la base de «hoy»: la cola de repaso, la semana actual y la lección que
  toca dependen de ella.

## 1.5 `Rails.application.initialize!`: los initializers

`config/environment.rb` llama a `initialize!`, que ejecuta los **initializers** en un orden
calculado (cada uno puede declarar `before:` y `after:`). Algunos de los más importantes, en
orden:

```mermaid
flowchart TB
    A["1. Configuración del entorno<br/>config/environments/development.rb o production.rb"] --> B["2. Initializers de los railties<br/>(logger, caché, I18n, Active Record…)"]
    B --> C["3. Las rutas de autocarga<br/>app/*, y con packs-rails también packs/*/app/*"]
    C --> D["4. Zeitwerk se configura<br/>(el cargador de clases)"]
    D --> E["5. config/initializers/*.rb de la app<br/>y de cada pack, en orden alfabético"]
    E --> F["6. to_prepare<br/>(y otra vez en cada recarga en desarrollo)"]
    F --> G["7. Las rutas: config/routes.rb"]
    G --> H["8. eager_load! si toca"]
    H --> I["Middleware construido:<br/>la app es un objeto Rack listo"]
```

**En esta app:**

| Initializer | Qué deja preparado |
|---|---|
| `config/initializers/content_security_policy.rb` | La política de seguridad de contenidos (qué scripts y estilos puede cargar el navegador) |
| `config/initializers/filter_parameter_logging.rb` | Qué parámetros no se escriben en el log |
| `config/initializers/inflections.rb` | Reglas de plural y singular |
| `packs/kanji_study/config/initializers/plan_week_sections.rb` | Registra las secciones de kanji y familias en la página de una semana |
| `packs/kanji_study/config/initializers/srs_card_faces.rb` | Registra cómo se dibujan las caras de una tarjeta de kanji |

Los dos últimos están en `to_prepare` por una razón que se explica en 1.7.

### `packs-rails`: cómo un pack se vuelve parte de la app

`packs-rails` lee cada `packs/*/package.yml` y añade las carpetas del pack a las que Rails
ya trata como suyas:

| Carpeta del pack | Equivale a | Efecto |
|---|---|---|
| `packs/srs/app/models` | `app/models` | `Srs::Card` se encuentra en `packs/srs/app/models/srs/card.rb` |
| `packs/srs/app/views` | `app/views` | Sus vistas entran en la búsqueda de plantillas |
| `packs/srs/config/initializers` | `config/initializers` | Sus initializers corren en el arranque |
| `packs/srs/config/routes/srs.rb` | Un trozo de rutas | `draw(:srs)` en `config/routes.rb` lo carga |
| `packs/srs/lib/tasks` | `lib/tasks` | Sus tareas de Rake (`minna:import`) |

Para Rails, un pack no es un mecanismo nuevo: son más carpetas en las listas que ya usaba.

## 1.6 Zeitwerk: por qué no hay `require` en el código

Rails usa **Zeitwerk** para cargar las clases. La regla es una convención:

> El nombre de la constante sale de la ruta del archivo, relativa a una carpeta de autocarga:
> `srs/review_queue.rb` define `Srs::ReviewQueue`.

```mermaid
sequenceDiagram
    participant C as Código
    participant Z as Zeitwerk
    participant FS as Disco

    C->>Z: Srs::ReviewQueue (constante aún no cargada)
    Z->>FS: ¿srs/review_queue.rb en alguna carpeta de autocarga?
    FS-->>Z: packs/srs/app/services/srs/review_queue.rb
    Z->>Z: require del archivo
    Z-->>C: la clase, ya definida
```

- **En desarrollo** (`eager_load = false`) cada clase se carga la primera vez que se usa. El
  arranque es rápido.
- **En producción** (`eager_load = true`) se cargan todas al arrancar. La primera request no
  paga el coste, los errores de nombres aparecen al arrancar y el código compartido entre
  procesos usa menos memoria (*copy-on-write* tras un `fork`).

> **Teoría: convención sobre configuración.** Rails sustituye la configuración explícita por
> convenciones de nombres:
> - la clase `Kanji` usa la tabla `kanjis`;
> - `KanjisController#show` renderiza `kanjis/show.html.erb`;
> - `Srs::Card` vive en `srs/card.rb`.
>
> El precio es que hay que conocer las convenciones para encontrar las cosas. Por eso leer
> una app Rails empieza por aprenderlas.

## 1.7 Desarrollo: recargar el código sin reiniciar

Con `enable_reloading = true` (desarrollo), en cada request Rails pregunta a un vigilante de
archivos si algo cambió. Si cambió, **descarga todas las constantes autocargadas** y las
vuelve a cargar cuando se usen.

```mermaid
sequenceDiagram
    participant P as Puma (hilo)
    participant R as ActionDispatch::Reloader
    participant W as Vigilante de archivos
    participant Z as Zeitwerk

    P->>R: llega una request
    R->>W: ¿cambió algún archivo de app/ o packs/?
    alt cambió
        R->>Z: unload: olvida Srs::ReviewQueue, PlanWeekSections…
        R->>R: corre los bloques to_prepare otra vez
    end
    R->>P: sigue la request con el código al día
```

Por eso existe **`to_prepare`**. `PlanWeekSections` es un módulo autocargado: al recargar,
Rails lo descarta y el módulo nuevo empieza con el registro vacío. Un registro hecho en un
initializer normal se perdería en la primera recarga. Dentro de `to_prepare` se repite tras
cada recarga.

**En esta app**, la comprobación del vigilante es lo que hace lento el modo desarrollo. Docker
en Windows comparte la carpeta del proyecto a través de OneDrive, y revisar archivos ahí es
caro: cada página tarda unos 1,9 s, y Rails solo usa 0,3 s ([backlog §11](../backlog.md)). En
producción no hay recarga y las páginas tardan unos 0,1 s.

## 1.8 Puma: procesos, hilos y el GVL

Cuando la app está lista, Puma abre el puerto y espera.

```mermaid
flowchart LR
    NET["Conexiones TCP"] --> ACC["Puma: hilo que acepta"]
    ACC --> T1["Hilo 1"]
    ACC --> T2["Hilo 2"]
    ACC --> T3["Hilo 3"]
    T1 & T2 & T3 --> APP["La app Rack<br/>(la misma para todos)"]
    T1 & T2 & T3 --> POOL[("Pool de conexiones<br/>a PostgreSQL")]
```

- **Hilos.** Cada request ocupa un hilo de principio a fin. Con `RAILS_MAX_THREADS=3`, un
  proceso atiende 3 requests a la vez.
- **El GVL** (*Global VM Lock*) de CRuby deja que solo un hilo ejecute código Ruby a la vez.
  Mientras un hilo **espera** (una consulta a PostgreSQL, leer un archivo), suelta el GVL y
  otro hilo avanza. Los hilos sirven porque una app web pasa mucho tiempo esperando E/S, y
  más hilos rinden cada vez menos cuanto más tiempo de CPU usa la app.
- **Procesos (*workers*).** Para usar varios núcleos, Puma puede hacer `fork` en varios
  procesos (`WEB_CONCURRENCY`), cada uno con sus hilos. Esta app usa uno, porque tiene un
  solo usuario.
- **El pool de conexiones.** Cada hilo que consulta la base toma prestada una conexión del
  pool y la devuelve al terminar la request. El pool necesita al menos tantas conexiones como
  hilos: `max_connections` en `config/database.yml` sale de la misma variable,
  `RAILS_MAX_THREADS`.

> **Teoría: modelos de concurrencia en servidores web.**
> - **Un proceso por request** (CGI, años 90): simple, pero caro.
> - ***Prefork***: un conjunto de procesos que se reutilizan. Así trabajaban Apache con
>   mod_php y Unicorn.
> - **Hilos dentro de un proceso**: el modelo de Puma.
> - **Bucle de eventos** (Node.js, nginx): un hilo atiende muchas conexiones sin bloquearse.
>
> Puma combina *prefork* con hilos. La elección depende de cuánto espera la app frente a cuánto
> calcula. El artículo clásico sobre el problema de muchas conexiones a la vez es «The C10K
> problem» de Dan Kegel (1999).

## 1.9 Qué queda en memoria al terminar el arranque

| Qué | Dónde | Vive hasta |
|---|---|---|
| La configuración (`Rails.application.config`) | El proceso | Que el proceso termina |
| La tabla de rutas compilada | `Rails.application.routes` | Que el proceso termina (en desarrollo se recarga si cambian) |
| La pila de middleware | `Rails.application.middleware` | Que el proceso termina |
| Los registros (`PlanWeekSections`, `Srs::CardFaces`) | Variables de módulo | La próxima recarga (desarrollo) o el fin del proceso |
| Las plantillas compiladas (ERB → métodos de Ruby) | Caché de Action View | La próxima recarga |
| El pool de conexiones | Active Record | Que el proceso termina |
| **Los datos** | PostgreSQL, no la memoria | Siempre |

La última fila es la clave de todo el diseño web: **el proceso no guarda el estado de un
usuario entre requests**. Lo que tiene que sobrevivir va a la base de datos, a una cookie o a
una caché externa. Por eso un proceso se puede reiniciar, o duplicar, sin perder nada.

## Para comprobarlo

```sh
docker compose run --rm web bin/rails runner 'puts Rails.application.config.eager_load'
docker compose run --rm web bin/rails runner 'puts ActiveSupport::Dependencies.autoload_paths.grep(/packs/)'
docker compose run --rm web bin/rails runner 'puts PlanWeekSections.all.map(&:key).inspect'
docker compose run --rm web bin/rails zeitwerk:check   # ¿cumplen todos los archivos la convención?
docker compose run --rm web bin/rails middleware        # la pila del capítulo siguiente
```

Siguiente: [2. De la request a la respuesta](02-request.md).
