import { Controller } from "@hotwired/stimulus"

// Sidebar: colapsable en escritorio y cajón deslizable en móvil.
//
// El estado vive en atributos del <body> (data-collapsed, data-open) y Tailwind anima
// según ellos (variantes group-data-*). El colapso se guarda en una cookie para que el
// servidor renderice el estado correcto y no haya parpadeo al navegar con Turbo.
//
// Cajón (móvil): los botones que lo abren (target "opener", p. ej. «Más») reflejan su
// estado en aria-expanded. Al abrir, el foco va al ✕ (target "closeButton"); al cerrar
// (✕, fondo o Escape) vuelve al botón que lo abrió.
//
// Menús desplegables (Kanji, Lecciones): el botón abre o cierra su lista (aria-controls)
// y el estado se guarda en la cookie nav_group_<key> para que el servidor lo renderice.
// El tutorial pide abrir el menú que contiene un paso con el evento tour:reveal.
export default class extends Controller {
  static targets = ["toggle", "opener", "closeButton"]

  toggleCollapsed() {
    const collapsed = !this.element.hasAttribute("data-collapsed")
    this.element.toggleAttribute("data-collapsed", collapsed)
    document.cookie = `sidebar_collapsed=${collapsed ? 1 : 0}; path=/; max-age=31536000; SameSite=Lax`
    this.#syncAria(collapsed)
  }

  open(event) {
    this.opener = event?.currentTarget
    this.element.setAttribute("data-open", "")
    this.#syncExpanded(true)
    if (this.hasCloseButtonTarget) this.closeButtonTarget.focus()
  }

  close() {
    if (!this.element.hasAttribute("data-open")) return

    this.element.removeAttribute("data-open")
    this.#syncExpanded(false)
    this.opener?.focus()
    this.opener = null
  }

  toggleGroup({ currentTarget: button, params: { key } }) {
    const open = button.getAttribute("aria-expanded") !== "true"
    this.#setGroup(button, open)
    document.cookie = `nav_group_${key}=${open ? 1 : 0}; path=/; max-age=31536000; SameSite=Lax`
  }

  // Para el tutorial: abre el menú solo mientras se muestra el paso; a propósito no guarda
  // la cookie, para no cambiar el estado que dejó el usuario.
  revealGroup({ target }) {
    const button = target.closest("[data-nav-group]")?.querySelector("button[aria-controls]")
    if (button && button !== target) this.#setGroup(button, true)
  }

  #setGroup(button, open) {
    button.setAttribute("aria-expanded", String(open))
    document.getElementById(button.getAttribute("aria-controls")).hidden = !open
  }

  #syncAria(collapsed) {
    this.toggleTargets.forEach((button) => button.setAttribute("aria-expanded", String(!collapsed)))
  }

  #syncExpanded(open) {
    this.openerTargets.forEach((button) => button.setAttribute("aria-expanded", String(open)))
  }
}
