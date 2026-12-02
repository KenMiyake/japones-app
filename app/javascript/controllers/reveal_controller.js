import { Controller } from "@hotwired/stimulus"

// Tarjeta de repaso: "Mostrar respuesta" descubre el reverso y las respuestas.
// Teclado: espacio o Enter gira; con la tarjeta girada, 1–4 elige la respuesta.
//
// Sola en la página (/review), el teclado se escucha en toda la ventana
// (keydown@window). Dentro de otra página (una lección), la tarjeta es enfocable
// (tabindex) y solo escucha el teclado con el foco dentro, para que la barra
// espaciadora siga desplazando la página. Si se respondió con el teclado, la tarjeta
// siguiente recupera el foco al volver, para seguir sin tocar el ratón.
const REFOCUS_KEY = "reveal:refocus"
const REFOCUS_WINDOW_MS = 5000

export default class extends Controller {
  static targets = ["back", "show", "answers"]

  connect() {
    const answeredAt = Number(sessionStorage.getItem(REFOCUS_KEY))
    sessionStorage.removeItem(REFOCUS_KEY)
    if (this.focusable && Date.now() - answeredAt < REFOCUS_WINDOW_MS) {
      this.element.focus({ preventScroll: true })
    }
  }

  // También se llama al tocar la tarjeta: si ya está girada no hace nada, para que
  // un toque sobre el reverso no robe el foco ni repita el giro.
  show() {
    if (!this.backTarget.hidden) return

    this.backTarget.hidden = false
    this.answersTarget.hidden = false
    this.showTarget.hidden = true
    // Con teclado, el foco va a "Bien". En táctil va al reverso sin desplazar la página,
    // para que el lector de pantalla lo anuncie y el foco no se pierda.
    if (window.matchMedia("(pointer: coarse)").matches) {
      this.backTarget.focus({ preventScroll: true })
    } else {
      this.answersTarget.querySelector("[data-rating='3']")?.focus()
    }
  }

  key(event) {
    if (event.target.closest("input, textarea, select") || event.metaKey || event.ctrlKey || event.altKey) return

    const revealed = !this.backTarget.hidden
    if (!revealed && (event.key === " " || event.key === "Enter")) {
      event.preventDefault()
      this.show()
    } else if (revealed && ["1", "2", "3", "4"].includes(event.key)) {
      event.preventDefault()
      if (this.focusable) sessionStorage.setItem(REFOCUS_KEY, String(Date.now()))
      this.answersTarget.querySelector(`[data-rating='${event.key}']`)?.click()
    }
  }

  // Solo las tarjetas dentro de otra página tienen tabindex.
  get focusable() {
    return this.element.hasAttribute("tabindex")
  }
}
