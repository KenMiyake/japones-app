# 8. Rutas, controladores y vistas

Estas tres piezas forman el camino de cada pantalla: la **ruta** dice qué controlador atiende
la URL, el **controlador** prepara los datos y la **vista** los convierte en HTML. El
recorrido completo de una request está en
[Por dentro, capítulo 2](../por-dentro/02-request.md).

## 8.1 Rutas

### Recursos: las 7 acciones

```ruby
resources :words, except: :show
```

| Método y URL | Acción | Helper | Para qué |
|---|---|---|---|
| `GET /words` | `index` | `words_path` | Lista |
| `GET /words/new` | `new` | `new_word_path` | Formulario nuevo |
| `POST /words` | `create` | `words_path` | Crear |
| `GET /words/:id` | `show` | `word_path(w)` | Ver uno (aquí excluida) |
| `GET /words/:id/edit` | `edit` | `edit_word_path(w)` | Formulario de edición |
| `PATCH /words/:id` | `update` | `word_path(w)` | Guardar cambios |
| `DELETE /words/:id` | `destroy` | `word_path(w)` | Borrar |

`only:` y `except:` limitan las acciones. `resource` (singular) es para algo de lo que solo
hay uno, sin `:id`: `resource :review` → `GET /review`.

### Anidar, agrupar y acciones extra

```ruby
resources :kanjis do
  resource :known_mark, only: %i[create destroy]        # POST/DELETE /kanjis/:kanji_id/known_mark
  resources :cards, only: [], param: :card_type, controller: "kanji_cards" do
    post :forgot, on: :member                            # POST /kanjis/:kanji_id/cards/:card_type/forgot
  end
end

scope module: :srs do                     # el controlador está en Srs::, la URL no cambia
  resource :review, only: :show          # GET /review → Srs::ReviewsController#show
end

namespace :admin do                       # Admin:: y además /admin en la URL
  resources :users
end

get "leeches", to: redirect("/difficult")   # una redirección permanente
root "home#show"                            # la portada
```

Antes de añadir `post :marcar` a un recurso, conviene preguntarse si no es **otro recurso**:
«marcar como sabido» es crear una `known_mark`
([Por dentro, 2.4](../por-dentro/02-request.md#24-el-router-de-la-url-a-un-controlador)).

## 8.2 Controladores

```ruby
module KanjiStudy
  class WordsController < ApplicationController
    before_action :set_word, only: %i[edit update destroy]

    def index
      @words = Word.order(:text)            # @: lo verá la vista
    end

    def create
      @word = Word.new(word_params)
      if @word.save
        redirect_to words_path, notice: "Palabra creada.", status: :see_other
      else
        render :new, status: :unprocessable_content      # 422 con el formulario y sus errores
      end
    end

    private

    def set_word
      @word = Word.find(params[:id])
    end

    def word_params
      params.expect(word: %i[text reading meaning_es lesson_id])   # strong parameters
    end
  end
end
```

Es una versión simplificada del controlador real (`packs/kanji_study/app/controllers/kanji_study/words_controller.rb`,
que además busca mientras escribes y puede volver a la ficha de un kanji). Es la forma típica
de casi todo controlador Rails: buscar, guardar, redirigir o volver a
mostrar con errores.

| Herramienta | Para qué |
|---|---|
| `before_action :x, only:` | Preparar algo antes de varias acciones |
| `params` | Lo que llega de la URL y del formulario |
| `params.expect(...)` | Exigir y filtrar (Rails 8; antes `require(...).permit(...)`) |
| `render :accion, status:` | Mostrar una plantilla (sin cambiar la URL) |
| `redirect_to ruta, notice:` | Mandar al navegador a otra URL, con un aviso |
| `head :no_content` | Responder solo con un código |
| `respond_to { \|f\| f.html; f.turbo_stream }` | Responder según el formato pedido |
| `flash[:alert]`, `notice:` | Avisos que se muestran en la página siguiente |

## 8.3 Vistas: ERB

```erb
<% content_for :title, "Palabras" %>

<h1>Palabras</h1>

<% if @words.empty? %>
  <p>Todavía no hay palabras.</p>
<% else %>
  <ul>
    <% @words.each do |word| %>
      <li><%= link_to word.text, edit_word_path(word) %> — <%= word.reading %></li>
    <% end %>
  </ul>
<% end %>
```

- `<% %>` ejecuta y `<%= %>` escribe, escapando el HTML (contra XSS).
- `<%# %>` es un comentario.
- Las variables `@` vienen del controlador.

### Helpers que se usan siempre

```erb
<%= link_to "Ver lección →", lesson_path(lesson), class: "…" %>
<%= button_to "Deshacer", review_undo_path, params: { review: firmado } %>   <%# un formulario de un botón %>
<%= image_tag "logo.png" %>
<%= l(Date.current, format: "%-d de %B") %>            <%# fecha localizada: «15 de diciembre» %>
<%= t("tutorial.open") %>                               <%# texto traducido %>
<%= pluralize(3, "tarjeta") %>                          <%# «3 tarjetas» %>
<%= dom_id(kanji) %>                                    <%# «kanji_12», para Turbo %>
```

### Formularios: `form_with`

```erb
<%= form_with model: @word do |f| %>              <%# POST /words o PATCH /words/:id según el objeto %>
  <%= f.label :text, "Palabra" %>
  <%= f.text_field :text %>
  <% @word.errors.full_messages_for(:text).each do |msg| %>
    <p class="text-shu"><%= msg %></p>
  <% end %>
  <%= f.submit "Guardar" %>
<% end %>
```

`form_with model:` deduce la URL y el método: crear si el objeto es nuevo, actualizar si ya
existe. Además añade el token CSRF.

### Partials, layouts y `content_for`

```erb
<%= render "layouts/sidebar" %>                       <%# _sidebar.html.erb %>
<%= render @words %>                                  <%# _word.html.erb por cada palabra %>
<%= render "kanji_study/plan_weeks/section", plan_week: @plan_week %>   <%# con un local %>
```

`content_for :nombre` en una vista deja contenido que el layout recoge con
`yield :nombre`. **En esta app** se usa para el título, el modo foco, el recorrido guiado y las
migas de pan.

### Componentes (ViewComponent)

```ruby
class Ui::BadgeComponent < ApplicationComponent
  def initialize(text, tone: :neutral)
    @text = text
    @tone = tone
  end
end
```

```erb
<%= render Ui::BadgeComponent.new("sabido", tone: :accent) %>
```

Un componente es una clase con su plantilla: declara sus argumentos, puede tener lógica
propia y se prueba solo. **En esta app** se usan para piezas que se repiten con
comportamiento, como la tarjeta de repaso ([`app/components`](../../app/components/README.md)).

## 8.4 Hotwire, lo justo para empezar

| Quieres… | Escribe |
|---|---|
| Navegar sin recargar | Nada: Turbo Drive lo hace con los enlaces y formularios normales |
| Actualizar solo una región | Envuelve la región en `<%= turbo_frame_tag "lista" do %>…<% end %>` |
| Cambiar varias partes tras un POST | Una vista `accion.turbo_stream.erb` con `turbo_stream.replace dom_id(x), …` |
| Comportamiento local (abrir, girar, copiar) | Un controlador de Stimulus: `data-controller="reveal"` y `data-action="click->reveal#show"` |

```js
// app/javascript/controllers/hola_controller.js → data-controller="hola"
import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  static targets = ["nombre"]                 // data-hola-target="nombre"
  saludar() { alert(`Hola, ${this.nombreTarget.value}`) }   // data-action="hola#saludar"
}
```

El detalle de Turbo y Stimulus está en el [flujo de la aplicación](../flujo-de-la-aplicacion.md).

## Ejercicios

1. Sigue `GET /words` de la ruta a la vista. Anota el archivo de cada paso.
2. ¿Qué URL y qué método genera `form_with model: KanjiStudy::Word.new`? ¿Y con una palabra
   ya guardada?
3. Añade (en una rama) una página `GET /about` con su ruta, su controlador y su vista. ¿Qué
   archivos creaste y por qué se llaman así?
4. Escribe un controlador de Stimulus que cuente los clics de un botón y lo muestre.

Siguiente: [9. Tests, tareas y herramientas](09-tests-y-herramientas.md).
