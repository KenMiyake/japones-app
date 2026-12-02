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
      # Se bloquean todas (son pocas): también la anterior, que decide si el orden se mantiene.
      all_weeks = PlanWeek.ordered.lock.to_a
      weeks = all_weeks.select { |week| week.starts_on > @after }
      first = weeks.first
      raise Invalid, nothing_to_move_message(all_weeks) if first.nil?

      check_order!(first, all_weeks)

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
  def check_order!(first, all_weeks)
    new_start = first.starts_on + @days
    previous = all_weeks.select { |week| T.must(week.position) < T.must(first.position) }.last
    return if previous.nil? || new_start > previous.starts_on

    raise Invalid, "#{first.code} no puede empezar el #{day(new_start)}: #{previous.code} empieza el #{day(previous.starts_on)}."
  end

  # Si la fecha cae en la última semana, no hay nada detrás que correr: la última dura siete
  # días y no se puede alargar.
  def nothing_to_move_message(all_weeks)
    last = all_weeks.last
    if last && @after <= last.ends_on
      "#{last.code} es la última semana del plan y no se puede alargar."
    else
      "No hay semanas que empiecen después del #{day(@after)}."
    end
  end

  def day(date)
    I18n.l(date, format: "%-d %b")
  end
end
