# 4. La vista y el navegador

El controlador ya tiene los datos. Falta convertirlos en HTML (Action View) y que el navegador
lo muestre y lo haga interactivo (assets y Hotwire). Turbo y Stimulus se explican paso a paso,
con diagramas, en el [flujo de la aplicación](../flujo-de-la-aplicacion.md), secciones 4 a 10.
Aquí va el mecanismo de fondo.

## 4.1 Encontrar la plantilla

`render` (o el render implícito) busca una plantilla por **nombre, formato y manejador**:

```
srs/reviews/show . html . erb
└─ ruta ─┘ └acción┘ └formato┘ └manejador┘
```

Rails recorre los ***view paths*** en orden: `app/views` y, con `packs-rails`, los
`packs/*/app/views`. Elige la primera plantilla que coincide. El formato sale de la request:
una petición de Turbo Stream busca `toggle.turbo_stream.erb`.

## 4.2 De ERB a un método de Ruby

La primera vez que se usa una plantilla, Action View la **compila**: convierte el ERB en el
código de un método de Ruby y lo guarda. Las siguientes veces solo llama a ese método.

```erb
<h1><%= @kanji.meaning_es %></h1>
<% if @kanji.known? %><span>済</span><% end %>
```

Se convierte, simplificando, en:

```ruby
def _render_template(local_assigns, output_buffer)
  output_buffer << "<h1>".html_safe
  output_buffer << @kanji.meaning_es          # ← se escapa: < pasa a ser &lt;
  output_buffer << "</h1>\n".html_safe
  if @kanji.known?
    output_buffer << "<span>済</span>".html_safe
  end
end
```

- `<%= %>` escribe el resultado, y `<% %>` solo ejecuta.
- **Escapado automático.** Todo lo que se escribe con `<%= %>` se escapa salvo que esté
  marcado como seguro (`html_safe`). Es la defensa principal contra **XSS** (*cross-site
  scripting*): si alguien guarda `<script>` en el significado de un kanji, se muestra como
  texto. `raw` y `html_safe` desactivan esa defensa y casi nunca hacen falta.

## 4.3 Layout, `yield` y `content_for`

```mermaid
flowchart TB
    subgraph L["layouts/application.html.erb"]
        H["head: title (content_for :title), CSS, importmap"]
        B["body: controladores Stimulus, config del tutorial"]
        SB["render layouts/_sidebar"]
        TB["render layouts/_topbar (breadcrumbs, 今日の課, «?»)"]
        Y["yield → la vista de la acción"]
    end
    V["home/show.html.erb"] -- "content_for :title<br/>content_for :tour_variants" --> L
    V --> Y
```

**La vista se renderiza antes que el layout.** Por eso una vista puede dejar contenido con
`content_for :nombre` y el layout recogerlo con `content_for(:nombre)` o `yield :nombre`.

**En esta app**:
- `content_for :page_tour` dice qué guía ofrece el «?».
- `content_for :focus_mode` esconde el menú lateral en el repaso.
- `content_for :tour_variants` dice en qué estado está el Inicio, para elegir los textos del
  recorrido.

## 4.4 Cuatro formas de reutilizar vista

| Herramienta | Qué es | Cuándo | En esta app |
|---|---|---|---|
| **Partial** | Un trozo de ERB (`_kanji.html.erb`) que recibe *locals* | Repetir marcado sin lógica | `layouts/_sidebar`, las secciones de una lección |
| **Helper** | Un método de Ruby disponible en las vistas | Una pieza pequeña o un cálculo de presentación | `reading_tag`, `tutorial_config`, `breadcrumbs` |
| **Componente** (ViewComponent) | Una clase de Ruby con su plantilla, sus argumentos y sus tests | Una pieza con lógica propia que se usa en varios sitios | `Srs::ReviewCardComponent` (en /review y en cada lección), `Ui::BadgeComponent` |
| **Layout** | El marco común | Lo que comparten todas las páginas | `application.html.erb` |

> **Teoría.** Fowler llama ***Template View*** a una plantilla con marcadores que se rellenan
> con datos, frente a ***Transform View***, que transforma los datos en HTML con código (XSLT,
> o React visto así). ERB es *Template View*. Los componentes acercan la vista a la idea de
> «componentes» del frontend sin moverla al navegador
> ([ADR 0006](../decisions/0006-componentes-con-viewcomponent.md)).

## 4.5 I18n: los textos fuera del código

`t("tutorial.controls.next")` busca la clave en `config/locales/*.yml` y en los `locales` de
cada pack, en el idioma actual (`I18n.locale`, aquí `:es`). Los nombres de modelos y atributos
(`kanji_study/kanji.meaning_es`) y los mensajes de validación salen del mismo sitio. **En esta
app** el tutorial está entero en I18n
([tutorial e i18n](../tutorial-e-i18n.md)), y las demás pantallas tienen los textos en las
vistas.

## 4.6 El HTML llega al navegador: la ruta crítica de renderizado

```mermaid
flowchart LR
    R["Bytes de HTML"] --> DOM["DOM<br/>(árbol de elementos)"]
    R --> CSSD["Descarga del CSS<br/>(bloquea el pintado)"]
    CSSD --> CSSOM["CSSOM<br/>(árbol de estilos)"]
    DOM & CSSOM --> RT["Render tree"]
    RT --> LY["Layout<br/>(posiciones y tamaños)"]
    LY --> PT["Paint y composición"]
    R --> JS["Módulos JS<br/>(type=module: diferidos)"]
    JS --> HY["Stimulus conecta los<br/>controladores"]
```

- El CSS **bloquea el pintado**: el navegador no dibuja hasta tenerlo, para no mostrar la
  página sin estilos. Por eso conviene que sea uno solo y pequeño.
- Los `<script type="module">` se ejecutan **después** de analizar el HTML: no bloquean.
- Es el modelo de los navegadores modernos (la «ruta crítica de renderizado» de la
  documentación de MDN y web.dev).

## 4.7 Los assets: CSS y JavaScript sin compilar JavaScript

| Pieza | Qué hace | Por qué |
|---|---|---|
| **Tailwind** (`tailwindcss-rails`) | Lee las vistas, helpers y JS de la app y de los packs, y genera un CSS **solo con las clases que aparecen** | Un CSS pequeño, sin escribir CSS a mano ([ADR 0002](../decisions/0002-estilos-con-tailwind.md)) |
| **Propshaft** | Sirve `app/assets` añadiendo un *digest* (hash) al nombre: `tailwind-a023e578.css` | ***Cache busting***: el archivo se puede guardar en caché un año, porque si cambia, cambia su nombre |
| **importmap** | Un `<script type="importmap">` que traduce `"@hotwired/stimulus"` a una URL | El navegador carga módulos ES nativos. No hace falta Node, ni Webpack, ni empaquetar |

> **Teoría: caché HTTP.** `Cache-Control: max-age=31536000, immutable` en los archivos con
> digest, más `ETag` o `304 Not Modified` en el HTML, son las dos herramientas estándar
> ([RFC 9111](https://www.rfc-editor.org/rfc/rfc9111)). Lo que cambia poco se guarda mucho
> tiempo con un nombre versionado, y lo que cambia siempre se revalida.

## 4.8 Hotwire: HTML por la red

La app nunca manda JSON para dibujar. Manda HTML y lo coloca en la página de tres formas:

| Pieza | Qué reemplaza | Ejemplo en esta app |
|---|---|---|
| **Turbo Drive** | El `<body>` entero, sin recargar CSS ni JS | Cualquier enlace o formulario |
| **Turbo Frames** | Solo un `<turbo-frame>` de la página | El filtro por semana de la lista de kanji |
| **Turbo Streams** | Varios elementos sueltos, con acciones (`replace`, `append`…) | Marcar un kanji como sabido actualiza la ficha y dos contadores |
| **Stimulus** | Nada del servidor: JavaScript pequeño enganchado al HTML (`data-controller`) | `reveal` gira la tarjeta, `tour` el recorrido guiado y `sidebar` el menú |

```mermaid
flowchart TB
    Q{"¿El cambio necesita datos<br/>del servidor?"}
    Q -- "no (abrir un menú,<br/>girar una tarjeta)" --> ST["Stimulus"]
    Q -- "sí" --> P{"¿Qué parte cambia?"}
    P -- "la página entera" --> TD["Turbo Drive<br/>(enlace o formulario normal)"]
    P -- "una región" --> TF["Turbo Frame"]
    P -- "varias partes sueltas" --> TS["Turbo Stream"]
```

> **Teoría.**
> - **Mejora progresiva** (*progressive enhancement*, Steve Champeon, 2003): se construye
>   primero lo que funciona con HTML y formularios, y se mejora con JavaScript si lo hay.
>   Hotwire sigue esa idea: cada interacción tiene una versión sin JavaScript.
> - Lo opuesto es la **SPA** (*single-page application*), que pide JSON y dibuja en el
>   navegador.
> - La decisión de fondo es **dónde vive el estado de la interfaz**. En Hotwire vive en el
>   servidor y el HTML es la única fuente de verdad. En una SPA hay dos fuentes de verdad
>   (servidor y cliente) que sincronizar.

## 4.9 La vuelta completa

```mermaid
sequenceDiagram
    participant U as Tú
    participant ST as Stimulus (reveal)
    participant T as Turbo
    participant S as Rails

    U->>ST: espacio
    ST->>ST: muestra el reverso (sin red)
    U->>ST: tecla 3
    ST->>T: envía el formulario «Bien»
    T->>S: POST /review/answers (fetch)
    S-->>T: 303 → /review
    T->>S: GET /review
    S-->>T: HTML de la página siguiente
    T->>T: reemplaza el body, mantiene CSS y JS
    T->>ST: disconnect del controlador viejo,<br/>connect del nuevo
    ST-->>U: la tarjeta siguiente, lista para girar
```

Siguiente: [5. Arquitectura y teoría](05-arquitectura-y-teoria.md).
