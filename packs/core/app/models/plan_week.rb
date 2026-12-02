# typed: false

# Semana del plan de estudio (S1–S8): el camino de aprendizaje. Cubre un rango de lecciones
# de Minna, que puede solaparse con el de otra semana (L09 está en S4 y en S5).
#
# Solo se guarda el inicio: cada semana dura hasta la víspera de la siguiente, así que puede
# durar más de siete días (la S1 real va del 15 al 29-11). La última dura siete días.
class PlanWeek < ApplicationRecord
  CODE_FORMAT = /\AS\d+\z/

  validates :code, presence: true, uniqueness: true, format: { with: CODE_FORMAT }
  validates :position, presence: true, uniqueness: true,
                       numericality: { only_integer: true, greater_than: 0 }
  validates :starts_on, presence: true
  validates :first_lesson, :last_lesson, presence: true,
                                         numericality: { only_integer: true, greater_than: 0 }
  validate :lesson_range_is_ordered
  validate :starts_between_neighbours

  scope :ordered, -> { order(:position) }
  scope :covering_lesson, ->(number) { where(first_lesson: ..number, last_lesson: number..) }

  # La última semana que ya empezó, si todavía no ha terminado.
  def self.current(today = Date.current)
    week = where(starts_on: ..today).order(:starts_on).last
    week if week&.current?(today)
  end

  # Todas las semanas en orden, con su fin ya calculado (sin una consulta por semana).
  def self.ordered_with_ends
    weeks = ordered.to_a
    weeks.each_with_index { |week, index| week.next_starts_on = weeks[index + 1]&.starts_on }
  end

  # URLs con el código: /plan_weeks/S3
  def to_param
    code
  end

  def ends_on
    next_starts_on ? next_starts_on - 1 : starts_on + 6
  end

  # Número de días que dura (7 salvo si la siguiente empieza más tarde).
  def length_in_days
    (ends_on - starts_on).to_i + 1
  end

  def current?(today = Date.current)
    (starts_on..ends_on).cover?(today)
  end

  def lesson_numbers
    first_lesson..last_lesson
  end

  def lessons
    Lesson.where(number: lesson_numbers).ordered
  end

  # "L06–L07" o "L12" si la semana cubre una sola lección.
  def lessons_label
    [ first_lesson, last_lesson ].uniq.map { |n| format("L%02d", n) }.join("–")
  end

  attr_writer :next_starts_on

  def reload(...)
    remove_instance_variable(:@next_starts_on) if defined?(@next_starts_on)
    super
  end

  private

  def next_starts_on
    return @next_starts_on if defined?(@next_starts_on)

    @next_starts_on = neighbour_starts_on(:after)
  end

  def neighbour_starts_on(side)
    return if position.blank?

    scope = PlanWeek.where.not(id:)
    if side == :after
      scope.where(position: (position + 1)..).order(:position).pick(:starts_on)
    else
      scope.where(position: ...position).order(position: :desc).pick(:starts_on)
    end
  end

  # Las semanas no se solapan ni se desordenan: cada una empieza después que la anterior.
  def starts_between_neighbours
    return if starts_on.blank?

    previous = neighbour_starts_on(:before)
    following = neighbour_starts_on(:after)
    errors.add(:starts_on, "debe ser posterior al inicio de la semana anterior") if previous && starts_on <= previous
    errors.add(:starts_on, "debe ser anterior al inicio de la semana siguiente") if following && starts_on >= following
  end

  def lesson_range_is_ordered
    return if first_lesson.blank? || last_lesson.blank?
    return if last_lesson >= first_lesson

    errors.add(:last_lesson, :greater_than_or_equal_to, count: first_lesson)
  end
end
