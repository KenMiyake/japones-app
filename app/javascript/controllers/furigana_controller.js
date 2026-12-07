import { Controller } from "@hotwired/stimulus"

// Ajuste del furigana del menú (menú 私): al pasar el ratón (hover), siempre (always) o
// nunca (never). El valor vive en el atributo data-furigana del <body> (el CSS decide qué
// se ve) y se guarda en la cookie menu_furigana para que el servidor lo renderice igual en
// la siguiente página.
export default class extends Controller {
  static targets = ["option"]

  set({ params: { mode } }) {
    document.body.dataset.furigana = mode
    document.cookie = `menu_furigana=${mode}; path=/; max-age=31536000; SameSite=Lax`
    this.optionTargets.forEach((option) => {
      option.setAttribute("aria-checked", option.dataset.furiganaModeParam === mode)
    })
  }
}
