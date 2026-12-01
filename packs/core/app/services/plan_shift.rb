# typed: true

# Desplaza el plan: mueve N días (N puede ser negativo) el inicio de una semana y de todas
# las siguientes, sin tocar las anteriores. Como cada semana dura hasta la víspera de la
# siguiente, la semana anterior a la movida se alarga o se acorta.
#
#   PlanShift.call(from: PlanWeek.find_by!(code: "S3"), days: 7)
class PlanShift
  class Invalid < StandardError; end

  MAX_DAYS = 365

  def self.call(...)
    new(...).call
  end

  def initialize(from:, days:)
    @from = from
    @days = days
  end

  # Devuelve las semanas movidas, en orden.
  def call
    raise Invalid, "Indica un número de días distinto de cero." unless @days.is_a?(Integer) && @days.nonzero?
    raise Invalid, "Como mucho #{MAX_DAYS} días en cada sentido." if @days.abs > MAX_DAYS

    ApplicationRecord.transaction do
      weeks = PlanWeek.where(position: @from.position..).ordered.lock.to_a
      check_order!(T.must(weeks.first).starts_on + @days)

      # Mover todo el bloque a la vez conserva el orden interno; solo hay que vigilar el borde.
      PlanWeek.where(id: weeks.map(&:id))
              .update_all([ "starts_on = starts_on + ?::integer, updated_at = ?", @days, Time.current ])
      weeks.each(&:reload)
    end
  end

  private

  def check_order!(new_start)
    previous = PlanWeek.where(position: ...@from.position).ordered.last
    return if previous.nil? || new_start > previous.starts_on

    raise Invalid, "#{@from.code} no puede empezar el #{I18n.l(new_start, format: '%-d %b')}: " \
                   "#{previous.code} empieza el #{I18n.l(previous.starts_on, format: '%-d %b')}."
  end
end
