# Tutorial e i18n

Cómo funciona el tutorial de la app (el recorrido guiado), cómo cambiar sus pasos y cómo
agregar otro idioma con **i18n** (*internationalization*: preparar la app para varios
idiomas). Hoy el tutorial está en español; está listo para sumar inglés.

## Recorridos (desde diciembre de 2026)

Hay **varios recorridos**, todos en `config/locales/tutorial.es.yml`, bajo `tutorial.tours`:

| Recorrido | Qué enseña | Cómo se abre |
|---|---|---|
| `general` | **Recorrido de primer uso** ([ficha 0010](fichas/0010-recorrido-de-primer-uso.md)): el Inicio (repaso, lección de hoy, libro) en 5 pasos, y acaba con un botón al primer repaso | Solo, la primera vez, en el inicio; y desde 私 → «Ver tutorial general» (fuera del inicio, lleva al inicio y arranca allí) |
| `lesson` | **Guía de la lección:** kanji → vocabulario → «Estudiar tarjetas» → una tarjeta → «Deshacer» → checklist | Sola, la primera vez que se abre una lección (salvo en la visita en que se vio el general, a menos que se llegue con su botón final); y con «?» |
| `review`, `kanjis`, `kanji`, `plan` | La guía de esa pantalla | Con el botón **«?»** de la barra superior (o 私 → «Ayuda de esta pantalla») |

- Una vista ofrece su guía con `content_for :page_tour, "<clave>"`. El layout entrega al
  controlador el recorrido general y el de la pantalla (`TutorialHelper#tutorial_config`).
- Un paso puede llevar `open`: el elemento que se pulsa antes de mostrarlo (p. ej. la pestaña
  de la lección). Si el elemento del paso está fuera de la vista, la página se desplaza hasta él.
- **Variantes:** un paso puede cambiar según el estado de la pantalla. La vista declara sus
  estados con `content_for :tour_variants, "no_cards finished"` y el paso toma la primera de
  sus `variants` activa (el Inicio: sin tarjetas, libro terminado, lección sin guía).
- **Acción final:** el último paso puede llevar `action` (un `data-tour`) y `action_label`. Su
  botón principal pulsa ese elemento (p. ej. el enlace al repaso) en lugar de solo cerrar.
- Que un recorrido ya se vio se guarda por recorrido: `localStorage` `tutorial:v2:<clave>:done`.
  `/?tour=general` lo abre aunque ya se haya visto.
- Una guía de pantalla no arranca sola en la misma visita (`sessionStorage`) en que se vio el
  general: se pospone, para no encadenar recorridos. La excepción es la pantalla a la que lleva
  el botón final del general (la lección de hoy, cuando no hay tarjetas): al pulsarlo se deja
  la marca `tutorial:handoff`, y la página siguiente la consume y arranca su guía.
- `test/integration/tutorial_test.rb` comprueba los textos de todos los recorridos y que cada
  `target` y cada `open` existan en su pantalla (salvo los que dependen del estado, listados en
  el test).

## Qué es el tutorial

Un recorrido sobre la interfaz: oscurece la pantalla, resalta un elemento (el repaso del
inicio, la pestaña de una lección, el menú) con un foco animado y muestra al lado una tarjeta
que explica para qué sirve.

- **Cuándo aparece:** la primera vez que se entra al inicio, después de la animación de おかえり.
  Que ya se vio se guarda en el navegador (`localStorage`, clave `tutorial:v2:general:done`).
- **Volver a verlo:** menú 私 → **Ver tutorial general**.
- **Teclado:** → o Enter avanza, ← retrocede, Esc cierra.
- **En móvil** el sidebar está oculto: los pasos que lo resaltan muestran la tarjeta centrada. Los
  del recorrido general señalan el inicio, que sí se ve.

## Cómo está armado

```mermaid
flowchart LR
    Y["config/locales/tutorial.es.yml<br/>(pasos y textos)"] --> H["TutorialHelper#tutorial_config<br/>(I18n.t)"]
    H --> B["body data-tour-config-value<br/>(JSON)"]
    B --> S["tour_controller.js<br/>(Stimulus)"]
    D["data-tour=… en la interfaz<br/>(sidebar, barra superior)"] --> S
    S --> O["foco + tarjeta"]
```

| Pieza | Dónde | Qué hace |
|---|---|---|
| Textos y pasos | [`config/locales/tutorial.es.yml`](../config/locales/tutorial.es.yml) | La lista de pasos (`key`, `target`, `title`, `body`) y los textos de los botones. |
| Helper | [`app/helpers/tutorial_helper.rb`](../app/helpers/tutorial_helper.rb) | Lee los pasos con `I18n.t` en el idioma actual y decide si arranca solo (solo en el inicio). |
| Layout | `app/views/layouts/application.html.erb` | Pone en el `<body>` el controlador `tour` con los pasos en JSON. |
| Controlador | [`app/javascript/controllers/tour_controller.js`](../app/javascript/controllers/tour_controller.js) | Dibuja el foco y la tarjeta, navega entre pasos, guarda que se vio. **No tiene textos propios**: todo viene del archivo de traducción. Inserta los textos con `textContent`, nunca como HTML. |
| Elementos resaltables | `data-tour="…"` en `_sidebar.html.erb` y `_topbar.html.erb` | Cada sección del sidebar usa la `key` de su `NavItem` (`plan`, `pending`, `kanji`…). |

## Cambiar o agregar un paso

1. Si el paso resalta algo nuevo, ponle al elemento un atributo `data-tour="mi_elemento"`.
2. Agrega el paso en `tutorial.es.yml`, en el lugar del orden que corresponda:

   ```yaml
   - key: mi_paso
     target: mi_elemento   # opcional: sin target, la tarjeta va centrada
     title: Título del paso
     body: >-
       Texto del paso. Puede ocupar
       varias líneas.
   ```

3. Si el paso tiene que volver a mostrarse a quien ya vio el tutorial, cambia la versión de
   la clave en `tour_controller.js` (`STORAGE_PREFIX`: `tutorial:v2:` → `tutorial:v3:`).
4. Corre los tests: `test/integration/tutorial_test.rb` verifica que cada paso tenga título y
   texto y que cada `target` exista en la interfaz.

## Agregar inglés

1. **Traducir:** copia `config/locales/tutorial.es.yml` como `tutorial.en.yml`, cambia la
   primera línea `es:` por `en:` y traduce `title`, `body`, `open` y `controls`. **No
   traduzcas** `key` ni `target`.
2. **Habilitar el idioma** en `config/application.rb`:

   ```ruby
   config.i18n.available_locales = [ :es, :en ]
   ```

   Para las traducciones base de Rails en inglés (fechas, validaciones) no hace falta nada
   más: vienen con Rails (y `rails-i18n` trae las del español).
3. **Elegir el idioma en cada request.** Hoy la app siempre usa el idioma por defecto
   (`:es`). Una forma simple, en `ApplicationController`:

   ```ruby
   around_action :switch_locale

   def switch_locale(&action)
     locale = params[:locale].presence_in(I18n.available_locales.map(&:to_s)) || I18n.default_locale
     I18n.with_locale(locale, &action)
   end
   ```

   Y luego guardar la elección (cookie o, cuando haya usuarios, en sus preferencias).
4. **Test:** agrega a `tutorial_test.rb` un caso con `I18n.with_locale(:en)` que verifique
   que todos los pasos tienen texto.

### Hasta dónde llega hoy el i18n

Están en archivos de traducción el **tutorial**, los **nombres de modelos y atributos**, los
**mensajes de validación** y algunos textos de dominio (tipos de lectura, modos de práctica,
estados y tipos de tarjeta). **El resto de las pantallas tiene los textos escritos en español
directamente en las vistas.** Traducir toda la app requeriría moverlos a archivos de
traducción (`t(".titulo")` en cada vista); se puede hacer pantalla por pantalla cuando haga
falta.
