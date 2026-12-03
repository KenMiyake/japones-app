import { Controller } from "@hotwired/stimulus"

// Interruptor «Editar» (modo edición, ver LayoutHelper#editing?). Activa o desactiva
// data-editing en el <body>: el CSS muestra entonces lo marcado con data-edit-only.
// El estado se guarda en la cookie de sesión edit_mode para que el servidor renderice la
// página siguiente ya en el modo correcto (sin parpadeo); al cerrar el navegador se apaga.
//
// Al volver atrás, Turbo restaura una instantánea que puede tener el estado antiguo:
// al conectar se sincroniza con la cookie, que es la fuente de verdad.
const COOKIE = "edit_mode"

export default class extends Controller {
  connect() {
    this.#apply(this.#cookieOn())
  }

  toggle() {
    const editing = !document.body.hasAttribute("data-editing")
    document.cookie = `${COOKIE}=${editing ? 1 : 0}; path=/; SameSite=Lax`
    this.#apply(editing)
  }

  #apply(editing) {
    document.body.toggleAttribute("data-editing", editing)
    this.element.setAttribute("aria-pressed", String(editing))
    this.element.textContent = editing ? "Editando" : "Editar"
  }

  #cookieOn() {
    return document.cookie.split("; ").includes(`${COOKIE}=1`)
  }
}
