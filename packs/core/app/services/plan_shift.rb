# typed: true

# Desplaza el plan N días (N negativo adelanta) a partir de una fecha: todo lo que empieza
# después de esa fecha se corre N días y las anteriores no se tocan. Como cada semana dura
# hasta la víspera de la siguiente, la semana en curso ese día se alarga o se acorta N días.
#
#   PlanShift.call(after: Date.current, days: 3) # "me atrasé 3 días"
class PlanShift
  class Invalid < StandardError; end

  MAX_DAYS = 365

  def self.call(...)
    new(...).call
  end

  def initialize(after:, days:)
    @after = after
    @days = days
  end

  # Devuelve las semanas movidas, en orden.
  def call
    validate_days!

    ApplicationRecord.transaction do
      weeks = PlanWeek.where("starts_on > ?", @after).ordered.lock.to_a
      first = weeks.first
      raise Invalid, "No hay semanas que empiecen después del #{day(@after)}." if first.nil?

      check_order!(first)

      # Mover todo el bloque a la vez conserva el orden interno; solo hay que vigilar el borde.
      PlanWeek.where(id: weeks.map(&:id))
              .update_all([ "starts_on = starts_on + ?::integer, updated_at = ?", @days, Time.current ])
      weeks.each(&:reload)
    end
  end

  private

  def validate_days!
    raise Invalid, "Indica un número de días distinto de cero." unless @days.is_a?(Integer) && @days.nonzero?
    raise Invalid, "Como mucho #{MAX_DAYS} días en cada sentido." if @days.abs > MAX_DAYS
  end

  # La semana en curso no puede quedarse sin días: la movida debe seguir empezando después.
  def check_order!(first)
    new_start = first.starts_on + @days
    previous = PlanWeek.where(position: ...first.position).ordered.last
    return if previous.nil? || new_start > previous.starts_on

    raise Invalid, "#{first.code} no puede empezar el #{day(new_start)}: #{previous.code} empieza el #{day(previous.starts_on)}."
  end

  def day(date)
    I18n.l(date, format: "%-d %b")
  end
end
