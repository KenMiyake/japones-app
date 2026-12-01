import { Controller } from "@hotwired/stimulus"

// Vista previa de "Desplazar el plan": calcula las nuevas fechas de inicio en el navegador.
// Solo orienta; quien valida es el servidor (PlanShift).
export default class extends Controller {
  static targets = ["from", "days", "row", "preview", "error"]

  connect() {
    this.format = new Intl.DateTimeFormat("es", { weekday: "short", day: "numeric", month: "short" })
    this.preview()
  }

  preview() {
    // El desplegable y las filas siguen el mismo orden.
    const from = Number(this.rowTargets[this.fromTarget.selectedIndex]?.dataset.position)
    const days = Number.parseInt(this.daysTarget.value, 10) || 0
    let previousStart = null
    let error = ""

    this.rowTargets.forEach((row, index) => {
      const cell = this.previewTargets[index]
      const start = this.parse(row.dataset.startsOn)
      if (Number(row.dataset.position) < from || days === 0) {
        cell.textContent = "—"
        previousStart = start
        return
      }

      start.setDate(start.getDate() + days)
      cell.textContent = this.format.format(start)
      if (Number(row.dataset.position) === from && previousStart && start <= previousStart) {
        error = "Así empezaría antes o a la vez que la semana anterior."
      }
    })

    this.errorTarget.textContent = error
    this.errorTarget.hidden = error === ""
  }

  // "2026-11-30" como fecha local (new Date("2026-11-30") la tomaría en UTC).
  parse(iso) {
    const [year, month, day] = iso.split("-").map(Number)
    return new Date(year, month - 1, day)
  }
}
