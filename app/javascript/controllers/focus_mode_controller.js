import { Controller } from "@hotwired/stimulus"

// Modo enfocado en el escritorio (repaso): el <body> llega con data-focus y el CSS oculta
// el menú lateral. Esc o el botón «←» de la barra superior lo devuelven sin salir de la
// página. Al cargar otra página (o la tarjeta siguiente) manda otra vez lo que diga el
// servidor. En el móvil la salida es el «←» que lleva al inicio (layouts/focus_exit).
export default class extends Controller {
  exit() {
    this.element.removeAttribute("data-focus")
  }
}
