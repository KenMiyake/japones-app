import { Controller } from "@hotwired/stimulus"

// Tarjeta de repaso: "Mostrar respuesta" descubre el reverso y las respuestas.
// Teclado: espacio o Enter gira; con la tarjeta girada, 1–4 elige la respuesta.
export default class extends Controller {
  static targets = ["back", "show", "answers"]

  show() {
    this.backTarget.hidden = false
    this.answersTarget.hidden = false
    this.showTarget.hidden = true
    this.answersTarget.querySelector("[data-rating='3']")?.focus()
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
