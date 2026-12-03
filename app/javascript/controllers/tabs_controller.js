import { Controller } from "@hotwired/stimulus"

// Pestañas (patrón WAI-ARIA, activación automática). El servidor pinta el marcado ARIA y
// marca los paneles no elegidos con data-tab-inactive (ocultos por CSS, sin parpadeo); sin
// JavaScript, un <noscript> los muestra todos y las pestañas son enlaces a cada sección.
//
// La pestaña abierta: la del ancla de la URL (#kanji, #tarjetas…) o, si no hay, la que
// el servidor marcó con aria-selected (la primera, o ?tab=). Al cambiar de pestaña el
// ancla se actualiza con replaceState, para que recargar y los enlaces sigan funcionando.
// Teclado: ← → entre pestañas, Inicio y Fin a la primera y la última.
//
// Cualquier enlace a "#<panel>" dentro del controlador puede abrir su pestaña con
// data-action="tabs#select". Si además es target "shortcut" (p. ej. «Estudiar tarjetas»
// en la cabecera), se oculta mientras su pestaña está abierta.
export default class extends Controller {
  static targets = ["tab", "panel", "shortcut"]

  connect() {
    if (this.tabTargets.length < 2) return

    const tab = this.#tabFor(location.hash.slice(1)) ||
      this.tabTargets.find((t) => t.getAttribute("aria-selected") === "true") || this.tabTargets[0]
    this.#show(tab)
    // Con data-tabs-active, los paneles llevan un scroll-margin enorme: el salto del
    // navegador (o de Turbo) al ancla se queda arriba, con las pestañas a la vista.
    this.element.setAttribute("data-tabs-active", "")
  }

  select(event) {
    const tab = this.#tabFor(event.currentTarget.hash?.slice(1))
    if (!tab) return

    event.preventDefault()
    this.#open(tab)
    // Un atajo se oculta al abrir su pestaña: el foco pasa a la pestaña.
    if (event.currentTarget.hidden) tab.focus()
  }

  key(event) {
    const tabs = this.tabTargets
    const index = tabs.indexOf(event.currentTarget)
    const next = {
      ArrowRight: tabs[(index + 1) % tabs.length],
      ArrowLeft: tabs[(index - 1 + tabs.length) % tabs.length],
      Home: tabs[0],
      End: tabs[tabs.length - 1]
    }[event.key]
    if (!next) return

    event.preventDefault()
    this.#open(next)
    next.focus()
  }

  // Un enlace a "#<panel>" fuera de las pestañas (o el botón atrás del navegador).
  showFromHash() {
    const tab = this.#tabFor(location.hash.slice(1))
    if (tab) this.#show(tab)
  }

  #open(tab) {
    this.#show(tab)
    history.replaceState(history.state, "", `#${tab.getAttribute("aria-controls")}`)
  }

  #show(selected) {
    for (const tab of this.tabTargets) {
      const isSelected = tab === selected
      tab.setAttribute("aria-selected", String(isSelected))
      tab.tabIndex = isSelected ? 0 : -1
      const panel = this.panelTargets.find((p) => p.id === tab.getAttribute("aria-controls"))
      panel?.toggleAttribute("data-tab-inactive", !isSelected)
    }
    const open = selected.getAttribute("aria-controls")
    for (const link of this.shortcutTargets) link.hidden = link.hash === `#${open}`
  }

  #tabFor(id) {
    return id ? this.tabTargets.find((tab) => tab.getAttribute("aria-controls") === id) : undefined
  }
}
