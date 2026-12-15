# 2. De la request a la respuesta

Con la app arrancada, cada request recorre el mismo camino:

1. una petición HTTP entra por un socket;
2. Puma la convierte en un *hash* de Ruby;
3. ese *hash* atraviesa una cadena de capas (middleware);
4. el router elige un controlador;
5. el controlador consulta modelos y elige una respuesta;
6. vuelve un trío: estado, cabeceras y cuerpo.

Este capítulo sigue ese camino con las piezas que lo hacen posible en cualquier app Rails.

## 2.1 HTTP: el contrato

Todo empieza con **HTTP**, un protocolo de texto de pregunta y respuesta. Su semántica actual
está en el [RFC 9110](https://www.rfc-editor.org/rfc/rfc9110) (2022).

```http
POST /review/answers HTTP/1.1
Host: localhost:3100
Content-Type: application/x-www-form-urlencoded
Cookie: _japones_app_session=…
Accept: text/vnd.turbo-stream.html, text/html, application/xhtml+xml

authenticity_token=…&card_id=42&rating=good&return_to=%2Freview
```

```http
HTTP/1.1 303 See Other
Location: /review
Set-Cookie: _japones_app_session=…
```

Ideas de HTTP que Rails da por supuestas:

| Concepto | Qué significa | Dónde se ve en Rails |
|---|---|---|
| **Sin estado** (*stateless*) | Cada request lleva todo lo necesario; el servidor no recuerda la anterior | Lo que debe persistir va en una cookie de sesión o en la base |
| **Métodos seguros** (GET, HEAD) | No deben cambiar nada | Las acciones `index` y `show` solo leen |
| **Métodos idempotentes** (GET, PUT, DELETE) | Repetirlos deja el mismo resultado | `DELETE /kanjis/食/known_mark` dos veces deja el kanji sin marcar |
| **POST no es idempotente** | Repetirlo puede crear dos cosas | Por eso se redirige tras guardar (2.8) |
| **Códigos de estado** | 2xx bien, 3xx ve a otro sitio, 4xx error del cliente, 5xx error del servidor | `200`, `303 See Other`, `404`, `422 Unprocessable Content` |
| **Negociación de contenido** | `Accept` dice qué formatos acepta el cliente | `respond_to { |f| f.turbo_stream; f.html }` |

## 2.2 Rack: la interfaz entre el servidor y la app

Puma no sabe nada de Rails. Habla **Rack**, una interfaz mínima
([especificación](https://github.com/rack/rack/blob/main/SPEC.rdoc)): una app Rack es
cualquier objeto que responde a `call(env)` y devuelve `[estado, cabeceras, cuerpo]`.

```ruby
# Una app Rack completa:
app = ->(env) { [200, { "content-type" => "text/plain" }, ["Hola #{env['PATH_INFO']}"]] }
```

`env` es un *hash* con todo lo de la request: `REQUEST_METHOD`, `PATH_INFO`, `QUERY_STRING`,
las cabeceras como `HTTP_ACCEPT`, y el cuerpo en `rack.input`. **`Rails.application` es una
app Rack**: Puma llama a `Rails.application.call(env)` en un hilo.

> **Teoría.** Rack se inspira en WSGI de Python (PEP 333, 2003). Separar el servidor de la
> app permite cambiar Puma por otro servidor sin tocar Rails, y Rails por otro framework sin
> tocar Puma. Es el patrón de una interfaz común entre capas.

## 2.3 El middleware: una cadena de capas

Antes de llegar a tu código, la request atraviesa la **pila de middleware**. Cada capa es una
app Rack que envuelve a la siguiente: puede mirar o cambiar `env`, cortar y responder ella
misma, o pasar la request y retocar la respuesta a la vuelta.

```ruby
class Cronometro
  def initialize(app) = @app = app
  def call(env)
    inicio = Time.now
    estado, cabeceras, cuerpo = @app.call(env)          # pasa a la siguiente capa
    cabeceras["x-runtime"] = (Time.now - inicio).to_s    # retoca a la vuelta
    [estado, cabeceras, cuerpo]
  end
end
```

```mermaid
flowchart LR
    PUMA["Puma"] --> HA["HostAuthorization"]
    HA --> ST["Static<br/>(archivos de public/)"]
    ST --> EX["Executor<br/>(estado por request, recarga)"]
    EX --> RID["RequestId + RemoteIp"]
    RID --> LOG["Logger<br/>(Started GET …)"]
    LOG --> SE["ShowExceptions + DebugExceptions<br/>(errores → página 500/404)"]
    SE --> RL["Reloader<br/>(solo desarrollo)"]
    RL --> CK["Cookies → Session → Flash"]
    CK --> CSP["ContentSecurityPolicy"]
    CSP --> ETAG["Head, ConditionalGet, ETag"]
    ETAG --> RT["Router"]
```

Es una lista aproximada. La exacta de cada app se ve con `bin/rails middleware`.

| Capa | Qué resuelve |
|---|---|
| `ActionDispatch::HostAuthorization` | Solo acepta los dominios permitidos (contra ataques de *DNS rebinding*) |
| `ActionDispatch::Static` | Si la URL es un archivo de `public/` (o un asset), lo sirve y la request no sigue |
| `ActionDispatch::Executor` | Envuelve la request: devuelve las conexiones a la base y limpia el estado por request al terminar |
| `Rails::Rack::Logger` | Escribe `Started GET "/review"` en el log |
| `ActionDispatch::ShowExceptions` | Convierte una excepción no rescatada en una respuesta (`ActiveRecord::RecordNotFound` → 404) |
| `ActionDispatch::Cookies`, `Session::CookieStore` | Lee y firma las cookies. La sesión vive **dentro de una cookie cifrada** con `secret_key_base` |
| `ActionDispatch::Flash` | Los avisos que sobreviven a una redirección («Repaso deshecho.») |
| `Rack::ETag`, `Rack::ConditionalGet` | Calculan un ETag y responden `304 Not Modified` si el navegador ya tiene esa versión |

> **Teoría.** Es el patrón ***Pipes and Filters*** (Buschmann y otros, *POSA*, 1996): una
> cadena de filtros independientes que procesan un flujo. También es el *Decorator* del libro
> de la «banda de los cuatro» (Gamma y otros, 1994), porque cada capa envuelve a la siguiente
> con la misma interfaz. Lo transversal (log, seguridad, sesión) queda fuera de los
> controladores.

## 2.4 El router: de la URL a un controlador

```ruby
# config/routes.rb
Rails.application.routes.draw do
  draw(:srs)        # packs/srs/config/routes/srs.rb
  root "home#show"
end

# packs/srs/config/routes/srs.rb
scope module: :srs do
  resource :review, only: :show                                        # GET /review → Srs::ReviewsController#show
  resources :review_answers, only: :create, path: "review/answers"     # POST /review/answers → …#create
end
```

- Al arrancar, las rutas se compilan en una estructura de búsqueda (el motor se llama
  *Journey*). En cada request se compara el método y la ruta, y se sacan los parámetros: en
  `/kanjis/食`, `params[:id] = "食"`.
- `resources :kanjis` genera las 7 rutas REST: `index`, `show`, `new`, `create`, `edit`,
  `update` y `destroy`. Esa convención es la que se ve en todos los controladores.
- Los *helpers* de URL (`review_path`, `kanji_path(kanji)`) salen de las rutas. `kanji_path`
  usa `kanji.to_param`, y por eso esta app tiene URLs como `/kanjis/食` o `/lessons/L07`.

> **Teoría: REST.** Roy Fielding definió REST en su tesis doctoral (UC Irvine, 2000,
> [capítulo 5](https://ics.uci.edu/~fielding/pubs/dissertation/rest_arch_style.htm)) como el
> estilo de arquitectura de la web:
> - recursos identificados por URL;
> - una interfaz uniforme (los métodos HTTP);
> - representaciones (HTML, JSON);
> - interacciones sin estado.
>
> Rails lo convierte en convención: un recurso es un controlador con esas 7 acciones. Cuando
> una acción no encaja, se crea **otro recurso** en vez de un método nuevo:
> - «Deshacer» es `resource :review_undo` → `POST /review/undo`;
> - «marcar como sabido» es `resource :known_mark` → `POST/DELETE`.
>
> Es la idea de *CRUD sobre sustantivos* que explica cómo se organizan los controladores en
> Rails.

## 2.5 El controlador: el ciclo de una acción

El router instancia **un controlador nuevo por request** y llama a la acción. Alrededor de la
acción hay un ciclo fijo:

```mermaid
sequenceDiagram
    autonumber
    participant RT as Router
    participant C as Controlador (instancia nueva)
    participant CB as Callbacks
    participant A as Acción
    participant V as Render

    RT->>C: new + dispatch(:create, request)
    C->>CB: before_action (en orden)
    Note over CB: verify_authenticity_token (CSRF),<br/>set_kanji, etc. Si uno responde, la acción no corre
    CB->>A: create
    A->>A: params.expect, modelos, servicios
    A->>V: render o redirect_to (explícito)<br/>o render implícito de la plantilla
    V-->>C: cuerpo y estado
    C->>CB: after_action
    C-->>RT: [estado, cabeceras, cuerpo]
```

- **`params`** junta los parámetros de la ruta, de la URL (`?tab=tarjetas`) y del cuerpo del
  formulario. `params.expect(:card_id)` y `params.expect(kanji: [...])` (**strong
  parameters**) solo dejan pasar lo declarado. Así un formulario manipulado no puede escribir
  columnas que no le tocan (*mass assignment*).
- **CSRF.** `ActionController::Base` comprueba en cada request que no sea GET que el
  formulario traiga el `authenticity_token` de la sesión. Una página ajena no lo conoce, así
  que no puede enviar formularios en tu nombre. No es un middleware: es un `before_action`.
- **El render implícito.** Si la acción no llama a `render` ni a `redirect_to`, Rails
  renderiza `controlador/acción` (`srs/reviews/show.html.erb`). Por eso
  `ReviewsController#show` solo asigna variables.
- **Variables de instancia.** Lo que la acción guarda en `@card` lo ve la vista, porque Rails
  copia las variables de instancia del controlador al contexto de la plantilla.

**En esta app** los controladores son finos: piden y deciden. La lógica vive en servicios
(`Srs::Scheduler`, `Minna::CurrentLesson`) y modelos. Por ejemplo, `ReviewAnswersController`:

```ruby
def create
  card = Card.find(params.expect(:card_id))         # 404 si no existe (ShowExceptions)
  rating = params.expect(:rating)
  return head :unprocessable_content unless Scheduler::RATINGS.key?(rating)

  Scheduler.new.review!(card, rating)               # la lógica: un servicio
  redirect_to return_path, status: :see_other       # PRG (2.8)
end
```

> **Teoría.** Fowler (*Patterns of Enterprise Application Architecture*, 2002) llama ***Front
> Controller*** a un punto único que recibe todas las requests y las despacha: aquí, el
> router. Llama ***Page Controller*** a un objeto por acción o página: aquí, los controladores.
> Que el controlador sea fino y delegue en el modelo es la recomendación clásica de MVC ([capítulo 5](05-arquitectura-y-teoria.md)).

## 2.6 Elegir la respuesta: `respond_to` y los formatos

La misma acción puede responder distinto según lo que pida el cliente en `Accept`:

```ruby
respond_to do |format|
  format.turbo_stream                      # Turbo lo pide: toggle.turbo_stream.erb
  format.html { redirect_to known_kanjis_path }   # sin JavaScript: redirección normal
end
```

Esto es **mejora progresiva**: la app funciona con HTML plano, y Turbo, si está, la mejora.
**En esta app** marcar un kanji como sabido responde con Turbo Streams, y calificar una
tarjeta con una redirección.

## 2.7 Sesión, cookies y flash: el estado entre requests

HTTP no tiene estado, así que lo que debe sobrevivir entre una request y la siguiente viaja en
**cookies**:

| Mecanismo | Dónde vive | Para qué |
|---|---|---|
| Cookie de sesión (`session[...]`) | En el navegador, cifrada y firmada con `secret_key_base` | El token CSRF; en apps con usuarios, quién está conectado |
| Cookie propia (`cookies[...]`) | En el navegador | **En esta app**: `sidebar_collapsed` y el modo de furigana, para que el servidor los dibuje bien desde la primera vez |
| Flash (`flash[:notice]`) | Dentro de la sesión, solo hasta la request siguiente | «Repaso deshecho.» tras una redirección |
| `localStorage`, `sessionStorage` | Solo en el navegador; el servidor no lo ve | **En esta app**: qué recorridos guiados ya se vieron |

La elección importa: lo que el servidor necesita para dibujar va en cookies, y lo que solo
le importa al JavaScript, en `localStorage`.

## 2.8 Post/Redirect/Get

Tras un POST que cambia datos, se responde con una **redirección 303** a una página GET:

```mermaid
sequenceDiagram
    participant N as Navegador
    participant S as Servidor
    N->>S: POST /review/answers
    S->>S: guarda el repaso
    S-->>N: 303 See Other, Location /review
    N->>S: GET /review
    S-->>N: 200, la siguiente tarjeta
    Note over N: Recargar repite el GET, no el POST:<br/>no se guarda dos veces
```

Si el formulario tiene errores, no se redirige: se responde **422** con el formulario y sus
mensajes. Turbo necesita ese código para saber que tiene que mostrar el HTML de la respuesta.

## 2.9 Excepciones: cuando algo falla

```mermaid
flowchart LR
    A["Card.find(999)"] -- "ActiveRecord::RecordNotFound" --> C["El controlador no la rescata"]
    C --> SE["ShowExceptions la atrapa"]
    SE --> M{"¿Qué excepción?"}
    M -- "RecordNotFound,<br/>RoutingError" --> R404["404<br/>public/404.html"]
    M -- "InvalidAuthenticityToken" --> R422["422"]
    M -- "otra" --> R500["500<br/>public/500.html"]
```

En desarrollo, `DebugExceptions` muestra la traza en lugar de la página genérica. Un
controlador puede rescatar lo que espera (`rescue PlanShift::Invalid` en
`PlanShiftsController`) y convertirlo en un aviso para el usuario.

## 2.10 La request de principio a fin

```mermaid
sequenceDiagram
    autonumber
    participant N as Navegador
    participant P as Puma (hilo 2)
    participant MW as Middleware
    participant RT as Router
    participant C as Controlador
    participant AR as Active Record
    participant DB as PostgreSQL
    participant AV as Action View

    N->>P: GET /review
    P->>MW: Rails.application.call(env)
    MW->>MW: host, estáticos, log, cookies, sesión
    MW->>RT: env
    RT->>C: Srs::ReviewsController.new, show
    C->>AR: ReviewQueue#next_card
    AR->>DB: SQL (conexión prestada del pool)
    DB-->>AR: filas
    AR-->>C: objetos Srs::Card
    C->>AV: render implícito de srs/reviews/show
    AV-->>C: HTML
    C-->>MW: 200, cabeceras, cuerpo
    MW->>MW: ETag, cookies de vuelta, log «Completed 200 OK»
    MW-->>P: [200, cabeceras, cuerpo]
    P-->>N: respuesta HTTP
    Note over P: Executor devuelve la conexión al pool<br/>y el hilo queda libre
```

Siguiente: [3. Los datos: Active Record y PostgreSQL](03-datos.md).
