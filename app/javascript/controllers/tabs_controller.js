import { Controller } from "@hotwired/stimulus"

// Pestañas (patrón WAI-ARIA, activación automática). El servidor pinta el marcado ARIA
// y todos los paneles visibles: sin JavaScript se ven todas las secciones y las pestañas
// son enlaces a cada una. Al conectar, este controlador oculta los demás paneles.
//
// La pestaña abierta: la del ancla de la URL (#kanji, #tarjetas…) o, si no hay, la que
// el servidor marcó con aria-selected (la primera, o ?tab=). Al cambiar de pestaña el
// ancla se actualiza con replaceState, para que recargar y los enlaces sigan funcionando.
// Teclado: ← → entre pestañas, Inicio y Fin a la primera y la última.
//
// Cualquier enlace a "#<panel>" dentro del controlador puede abrir su pestaña con
// data-action="tabs#select" (p. ej. «Estudiar tarjetas» en la cabecera).
export default class extends Controller {
  static targets = ["tab", "panel"]

  connect() {
    if (this.tabTargets.length < 2) return

    const fromHash = this.#tabFor(location.hash.slice(1))
    const tab = fromHash || this.tabTargets.find((t) => t.getAttribute("aria-selected") === "true") || this.tabTargets[0]
    this.#show(tab)
    this.element.setAttribute("data-tabs-active", "")
    // El navegador (o Turbo) desplazó la página hasta el ancla; con pestañas, mejor
    // arriba, con la cabecera y las pestañas a la vista.
    if (fromHash) requestAnimationFrame(() => window.scrollTo(0, 0))
  }

  select(event) {
    const tab = this.#tabFor(event.currentTarget.hash?.slice(1))
    if (!tab) return

    event.preventDefault()
    this.#open(tab)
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
      if (panel) panel.hidden = !isSelected
    }
  }

  #tabFor(id) {
    return id ? this.tabTargets.find((tab) => tab.getAttribute("aria-controls") === id) : undefined
  }
}
