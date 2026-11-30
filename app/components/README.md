# Componentes de UI

Piezas de interfaz reutilizables hechas con [ViewComponent](https://viewcomponent.org):
cada componente es una clase Ruby (sus argumentos, su lógica) y, si su HTML es largo, una
plantilla `.html.erb` al lado. Se usan desde cualquier vista, también las de los packs:

```erb
<%= render Ui::PageHeaderComponent.new(kanji: "計画", reading: "けいかく", title: "Plan de estudio") %>
<%= render Ui::EmptyStateComponent.new do %>Todavía no hay grupos.<% end %>
```

## Los que hay

| Componente | Para qué |
|---|---|
| `Ui::PageHeaderComponent` | Encabezado de página: kanji, lectura, título y bajada opcional. |
| `Ui::SectionTitleComponent` | Título pequeño de una sección dentro de la página (`class:` para el margen). |
| `Ui::BadgeComponent` | Insignia con tono (`neutral`, `accent`, `warning`, `success`). Atajo: `badge "texto", tone: :accent`. |
| `Ui::EmptyStateComponent` | Caja punteada cuando no hay nada que mostrar; el texto va en el bloque. |
| `Ui::FormErrorsComponent` | Resumen de errores de un formulario; no muestra nada si no hay errores. |
| `Ui::BackLinkComponent` | Enlace "← volver" solo en el móvil (en escritorio lo hace la ruta de la barra superior). |

Las clases de los campos y botones de formulario siguen en
[`UiHelper`](../helpers/ui_helper.rb) (`ui_input_class`, `ui_button_class`): se aplican a
los helpers de Rails (`f.text_field`, `link_to`, `button_to`) y no necesitan un componente.

## Crear uno

1. `app/components/ui/<nombre>_component.rb`, heredando de `ApplicationComponent`:
   - argumentos en `initialize` (para clases extra, `class:`; ver `EmptyStateComponent`);
   - HTML corto en `call`, o largo en `<nombre>_component.html.erb`;
   - `render?` para no mostrar nada en algún caso (ver `FormErrorsComponent`).
2. Su test en `test/components/ui/`, con `render_inline` y `assert_selector`.
3. Agregarlo a la tabla de arriba.

Un componente que solo usa un pack puede vivir en `packs/<pack>/app/components/`.
Tailwind lee `app/components` igual que las vistas.
