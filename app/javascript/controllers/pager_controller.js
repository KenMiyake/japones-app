import { Controller } from "@hotwired/stimulus"

// Anterior / siguiente con las flechas del teclado (← →), además de los enlaces visibles.
// No actúa mientras se escribe en un campo, con teclas modificadoras ni con un diálogo abierto.
//
//   <nav data-controller="pager" data-action="keydown@window->pager#navigate">
//     <a data-pager-target="previous" href="…">←</a> <a data-pager-target="next" href="…">→</a>
//   </nav>
export default class extends Controller {
  static targets = ["previous", "next"]

  navigate(event) {
    if (event.defaultPrevented || event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return
    if (this.isTyping(event.target)) return
    if (document.querySelector("[aria-modal=true]")) return // un diálogo abierto (p. ej. el tutorial)

    let target = null
    if (event.key === "ArrowLeft" && this.hasPreviousTarget) target = this.previousTarget
    if (event.key === "ArrowRight" && this.hasNextTarget) target = this.nextTarget
    if (!target) return

    event.preventDefault()
    target.click()
  }

  isTyping(element) {
    return element instanceof HTMLElement &&
      (element.isContentEditable || element.closest("input, textarea, select, [contenteditable]") !== null)
  }
}
