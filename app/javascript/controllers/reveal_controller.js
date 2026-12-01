import { Controller } from "@hotwired/stimulus"

// Tarjeta de repaso: "Mostrar respuesta" descubre el reverso y las respuestas.
// Teclado: espacio o Enter gira; con la tarjeta girada, 1–4 elige la respuesta.
export default class extends Controller {
  static targets = ["back", "show", "answers"]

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
      this.answersTarget.querySelector(`[data-rating='${event.key}']`)?.click()
    }
  }
}
