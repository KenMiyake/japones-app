import { Controller } from "@hotwired/stimulus"

// Interruptor «Editar» (modo edición, ver EditModeHelper). Activa o desactiva
// data-editing en el <body>: el CSS muestra entonces lo marcado con data-edit-only.
// El estado se guarda en una cookie de sesión para que el servidor renderice la página
// siguiente ya en el modo correcto (sin parpadeo); al cerrar el navegador se apaga.
export default class extends Controller {
  toggle() {
    const editing = !document.body.hasAttribute("data-editing")
    document.body.toggleAttribute("data-editing", editing)
    document.cookie = `editing=${editing ? 1 : 0}; path=/; SameSite=Lax`
    this.element.setAttribute("aria-pressed", String(editing))
  }
}
