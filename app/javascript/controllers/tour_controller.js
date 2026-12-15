import { Controller } from "@hotwired/stimulus"

// Tutoriales: recorridos guiados sobre la interfaz.
//
// Los recorridos y sus textos vienen del servidor (I18n, config/locales/tutorial.<idioma>.yml)
// en data-tour-config-value: el general y, si la pantalla lo tiene, el suyo. Aquí no hay
// textos propios. Cada paso puede resaltar un elemento con data-tour="<target>" (un foco
// animado lo rodea y la tarjeta se ubica al lado) y pulsar antes otro con `open` (p. ej. la
// pestaña de una lección). Si el elemento no está visible, la tarjeta va centrada.
//
// tour#start abre el recorrido de data-tour-tour-param (por defecto, el general). Algunos
// arrancan solos la primera vez (autostart = su clave); con force, aunque ya se hayan visto
// (el general pedido desde 私 en otra pantalla llega al inicio con ?tour=general). Una guía de
// pantalla no arranca sola en la misma visita (sesión del navegador) en que se vio el general:
// se pospone a la siguiente, para no encadenar recorridos (ficha 0010). La excepción es la
// pantalla a la que lleva el propio recorrido con su botón final (p. ej. la lección de hoy,
// sin tarjetas): ahí la guía sí arranca, porque ir a ella fue lo que se eligió.
//
// El último paso puede llevar `action`: su botón principal pulsa ese elemento (p. ej. el
// enlace al repaso) en lugar de solo cerrar. Teclado: → o Enter avanza, ← retrocede, Esc cierra.
const GENERAL = "general"
const STORAGE_PREFIX = "tutorial:v2:"
const GENERAL_SEEN_THIS_VISIT = "tutorial:general:seen-this-visit"
const HANDOFF = "tutorial:handoff" // el botón final llevó a esta pantalla: su guía no se pospone
const AUTOSTART_DELAY = { general: 3800 } // el general deja terminar la animación de おかえり
const DEFAULT_DELAY = 700

export default class extends Controller {
  static values = { config: Object, autostart: String, force: Boolean }

  connect() {
    this.onKeydown = this.onKeydown.bind(this)
    this.onResize = () => this.position()
    // En la vista previa que Turbo pinta desde su caché no se hace nada: enseguida llega la
    // página de verdad, y es esa la que debe consumir el traspaso.
    if (document.documentElement.hasAttribute("data-turbo-preview")) return

    const handoff = sessionStorage.getItem(HANDOFF) === "1"
    sessionStorage.removeItem(HANDOFF)
    const tour = this.autostartValue
    if (!tour || !this.tours[tour]) return

    if (this.forceValue) {
      this.clearTourParam()
      this.timeout = setTimeout(() => this.start({ params: { tour } }), DEFAULT_DELAY)
    } else if (!localStorage.getItem(this.storageKey(tour)) && (handoff || !this.postponed(tour))) {
      this.timeout = setTimeout(() => this.start({ params: { tour } }), AUTOSTART_DELAY[tour] ?? DEFAULT_DELAY)
    }
  }

  disconnect() {
    clearTimeout(this.timeout)
    this.teardown()
  }

  start(event) {
    event?.preventDefault?.()
    clearTimeout(this.timeout)
    this.tour = this.tours[event?.params?.tour] ? event.params.tour : GENERAL
    if (this.steps.length === 0) return
    if (this.tour === GENERAL) sessionStorage.setItem(GENERAL_SEEN_THIS_VISIT, "1")
    this.index = 0
    this.build()
    document.addEventListener("keydown", this.onKeydown)
    window.addEventListener("resize", this.onResize)
    this.render()
  }

  next() {
    if (this.index < this.steps.length - 1) {
      this.index += 1
      this.render()
    } else {
      const action = this.actionElement
      this.finish()
      if (action) {
        sessionStorage.setItem(HANDOFF, "1")
        action.click()
      }
    }
  }

  previous() {
    if (this.index > 0) {
      this.index -= 1
      this.render()
    }
  }

  finish() {
    if (this.tour) localStorage.setItem(this.storageKey(this.tour), "1")
    this.teardown()
  }

  // --- privado ---

  get tours() {
    return this.configValue.tours || {}
  }

  get steps() {
    return this.tours[this.tour]?.steps || []
  }

  storageKey(tour) {
    return `${STORAGE_PREFIX}${tour}:done`
  }

  postponed(tour) {
    return tour !== GENERAL && sessionStorage.getItem(GENERAL_SEEN_THIS_VISIT) === "1"
  }

  // Quita ?tour=general de la dirección y el atributo force del <body>, para que ni recargar ni
  // volver atrás (Turbo restaura la página de su caché) lo abran otra vez.
  clearTourParam() {
    this.element.removeAttribute("data-tour-force-value")
    const url = new URL(window.location.href)
    if (!url.searchParams.has("tour")) return
    url.searchParams.delete("tour")
    history.replaceState(history.state, "", url)
  }

  // El elemento que pulsa el botón final del último paso, si existe en la pantalla.
  get actionElement() {
    const step = this.steps[this.index]
    if (!step?.action || this.index !== this.steps.length - 1) return null
    return document.querySelector(`[data-tour="${step.action}"]`)
  }

  get labels() {
    return this.configValue.labels || {}
  }

  onKeydown(event) {
    if (event.key === "Escape") this.finish()
    else if (event.key === "ArrowRight" || event.key === "Enter") { event.preventDefault(); this.next() }
    else if (event.key === "ArrowLeft") this.previous()
  }

  build() {
    this.teardown()
    this.root = document.createElement("div")
    this.root.setAttribute("role", "dialog")
    this.root.setAttribute("aria-modal", "true")
    this.root.setAttribute("aria-labelledby", "tour-title")
    this.root.className = "tour fixed inset-0 z-[60] print:hidden"

    // Foco: un recuadro con una sombra enorme que oscurece todo lo demás.
    this.spotlight = document.createElement("div")
    this.spotlight.className =
      "pointer-events-none fixed rounded-lg ring-2 ring-shu/70 transition-all duration-300 ease-out " +
      "shadow-[0_0_0_9999px_rgb(36_34_31/0.45)] motion-reduce:transition-none"

    this.card = document.createElement("div")
    this.card.className =
      "fixed w-[min(22rem,calc(100vw-2rem))] rounded-md border border-sumi/10 bg-washi p-5 text-sumi " +
      "shadow-[0_20px_48px_-16px_rgb(36_34_31/0.45)] transition-all duration-300 ease-out motion-reduce:transition-none"

    this.title = document.createElement("h2")
    this.title.id = "tour-title"
    this.title.className = "text-lg font-bold" // sans: Mincho solo para el japonés (D7)
    this.body = document.createElement("p")
    this.body.className = "mt-2 text-sm leading-relaxed text-sumi/80"

    const footer = document.createElement("div")
    footer.className = "mt-5 flex items-center gap-2"
    this.progress = document.createElement("span")
    this.progress.className = "mr-auto text-xs text-nezumi"
    this.skipButton = this.button(this.labels.skip, "text-nezumi hover:text-sumi", () => this.finish())
    this.previousButton = this.button(this.labels.previous, "text-nezumi hover:text-sumi", () => this.previous())
    this.nextButton = this.button(this.labels.next, "bg-sumi text-washi hover:bg-sumi/85", () => this.next())
    footer.append(this.progress, this.skipButton, this.previousButton, this.nextButton)

    this.card.append(this.title, this.body, footer)
    this.root.append(this.spotlight, this.card)
    document.body.appendChild(this.root)
  }

  button(label, classes, onClick) {
    const button = document.createElement("button")
    button.type = "button"
    button.textContent = label || ""
    button.className = `rounded-md px-3 py-1.5 text-sm font-medium transition-colors ${classes}`
    button.addEventListener("click", onClick)
    return button
  }

  render() {
    const step = this.steps[this.index]
    if (!step) return this.finish()

    this.title.textContent = step.title || ""
    this.body.textContent = step.body || ""
    this.progress.textContent = (this.labels.progress || "%{current} / %{total}")
      .replace("%{current}", this.index + 1)
      .replace("%{total}", this.steps.length)

    const last = this.index === this.steps.length - 1
    const action = this.actionElement
    this.nextButton.textContent = action ? (step.action_label || this.labels.finish) : (last ? this.labels.finish : this.labels.next)
    this.previousButton.hidden = this.index === 0
    this.skipButton.hidden = last && !action

    this.position()
    this.nextButton.focus()
  }

  position() {
    if (!this.root) return
    const step = this.steps[this.index]
    // Antes del paso, pulsa lo que haga falta (p. ej. la pestaña), si no está ya activo.
    const opener = step?.open && document.querySelector(`[data-tour="${step.open}"]`)
    if (opener && opener.getAttribute("aria-selected") !== "true") opener.click()

    const target = step?.target && document.querySelector(`[data-tour="${step.target}"]`)
    // Si está dentro de un menú cerrado del sidebar, que lo abra (controlador sidebar).
    target?.dispatchEvent(new CustomEvent("tour:reveal", { bubbles: true }))
    let rect = target?.getBoundingClientRect()
    const visible = rect && rect.width > 0 && rect.height > 0 && target.offsetParent !== null

    // Si está fuera de la vista (una página larga), la desplaza hasta él.
    if (visible && (rect.top < 64 || rect.bottom > window.innerHeight)) {
      target.scrollIntoView({ block: "center", behavior: "instant" })
      rect = target.getBoundingClientRect()
    }

    if (!visible) {
      // Sin elemento: foco de tamaño cero en el centro (todo oscuro) y tarjeta centrada.
      Object.assign(this.spotlight.style, { top: "50%", left: "50%", width: "0px", height: "0px" })
      this.spotlight.classList.remove("ring-2")
      const card = this.card.getBoundingClientRect()
      this.place((window.innerWidth - card.width) / 2, (window.innerHeight - card.height) / 2)
      return
    }

    const pad = 6
    this.spotlight.classList.add("ring-2")
    Object.assign(this.spotlight.style, {
      top: `${rect.top - pad}px`, left: `${rect.left - pad}px`,
      width: `${rect.width + pad * 2}px`, height: `${rect.height + pad * 2}px`
    })

    // Al lado derecho si el elemento está a la izquierda (sidebar); si no, debajo.
    const card = this.card.getBoundingClientRect()
    const gap = 16
    if (rect.right + gap + card.width < window.innerWidth && rect.left < window.innerWidth / 3) {
      this.place(rect.right + gap, rect.top + rect.height / 2 - card.height / 2)
    } else {
      this.place(rect.right - card.width, rect.bottom + gap)
    }
  }

  place(left, top) {
    const card = this.card.getBoundingClientRect()
    const margin = 16
    const x = Math.min(Math.max(left, margin), window.innerWidth - card.width - margin)
    const y = Math.min(Math.max(top, margin), window.innerHeight - card.height - margin)
    Object.assign(this.card.style, { left: `${x}px`, top: `${y}px` })
  }

  teardown() {
    document.removeEventListener("keydown", this.onKeydown)
    window.removeEventListener("resize", this.onResize)
    this.root?.remove()
    this.root = null
  }
}
