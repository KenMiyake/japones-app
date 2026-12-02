# typed: false

namespace :plan do
  desc "Ajusta las semanas al calendario real: S1 del 15 al 29-11-2026, S2 desde el 30-11 y luego semanal"
  task calendario_real: :environment do
    # Fechas absolutas: volver a correrla deja todo igual (idempotente).
    s2 = Date.new(2026, 11, 30)
    weeks = PlanWeek.ordered.to_a
    targets = weeks.to_h do |week|
      [ week, week.position == 1 ? Date.new(2026, 11, 15) : s2 + (7 * (week.position - 2)) ]
    end

    ApplicationRecord.transaction do
      # Cada fecha por separado podría desordenar el plan a medio camino: se escriben todas
      # y se valida al final.
      targets.each { |week, date| week.update_columns(starts_on: date, updated_at: Time.current) }
      invalid = weeks.map(&:reload).reject(&:valid?)
      raise "Semanas inválidas: #{invalid.map(&:code).join(' ')}" if invalid.any?
    end

    targets.each { |week, date| puts "#{week.code}: #{I18n.l(date, format: '%a %-d %b %Y')}" }
  end
end
