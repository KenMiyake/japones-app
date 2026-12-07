import { Controller } from "@hotwired/stimulus"

// Interruptor del furigana del menú (menú 私). El estado vive en el atributo data-furigana
// del <body> (el CSS oculta los <rt> del menú sin él) y se guarda en la cookie
// menu_furigana para que el servidor lo renderice igual en la siguiente página.
export default class extends Controller {
  static targets = ["state"]

  toggle() {
    const on = !document.body.hasAttribute("data-furigana")
    document.body.toggleAttribute("data-furigana", on)
    document.cookie = `menu_furigana=${on ? 1 : 0}; path=/; max-age=31536000; SameSite=Lax`
    this.element.setAttribute("aria-checked", on)
    if (this.hasStateTarget) this.stateTarget.textContent = on ? "Sí" : "No"
  }
}
