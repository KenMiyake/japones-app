import { Controller } from "@hotwired/stimulus"

// Vista previa de "Me atrasé o me adelanté": calcula las nuevas fechas de inicio en el
// navegador. Solo orienta; quien valida es el servidor (PlanShift).
export default class extends Controller {
  static targets = ["direction", "days", "after", "row", "preview", "error"]

  connect() {
    this.format = new Intl.DateTimeFormat("es", { weekday: "short", day: "numeric", month: "short" })
    this.preview()
  }

  preview() {
    const sign = this.directionTarget.value === "ahead" ? -1 : 1
    const days = sign * (Number.parseInt(this.daysTarget.value, 10) || 0)
    const after = this.afterTarget.value ? this.parse(this.afterTarget.value) : null
    let previousStart = null
    let moved = 0
    let error = ""

    this.rowTargets.forEach((row, index) => {
      const cell = this.previewTargets[index]
      const start = this.parse(row.dataset.startsOn)
      if (!after || days === 0 || start <= after) {
        cell.textContent = "—"
        previousStart = start
        return
      }

      start.setDate(start.getDate() + days)
      cell.textContent = this.format.format(start)
      if (moved === 0 && previousStart && start <= previousStart) {
        error = "Te adelantas más de lo que dura la semana en curso."
      }
      moved += 1
    })

    if (after && days !== 0 && moved === 0) error = "No hay semanas que empiecen después de esa fecha."
    this.errorTarget.textContent = error
    this.errorTarget.hidden = error === ""
  }

  // "2026-11-30" como fecha local (new Date("2026-11-30") la tomaría en UTC).
  parse(iso) {
    const [year, month, day] = iso.split("-").map(Number)
    return new Date(year, month - 1, day)
  }
}
