# typed: false

require "test_helper"

class PlanShiftTest < ActiveSupport::TestCase
  # Fixtures: S1 16-11, S4 07-12, S5 14-12 (la última, siete días)
  def starts
    PlanWeek.ordered.pluck(:code, :starts_on).to_h
  end

  test "a mitad de semana, alarga la semana en curso y corre las siguientes" do
    moved = PlanShift.call(after: Date.new(2026, 12, 9), days: 3)

    assert_equal %w[S5], moved.map(&:code)
    assert_equal({ "S1" => Date.new(2026, 11, 16), "S4" => Date.new(2026, 12, 7), "S5" => Date.new(2026, 12, 17) },
                 starts)
    assert_equal 10, plan_weeks(:s4).reload.length_in_days
  end

  test "la semana que empieza justo ese día es la que está en curso y no se mueve" do
    moved = PlanShift.call(after: Date.new(2026, 12, 7), days: 2)

    assert_equal %w[S5], moved.map(&:code)
  end

  test "antes de la S1, corre todo el plan" do
    PlanShift.call(after: Date.new(2026, 11, 1), days: 7)

    assert_equal [ Date.new(2026, 11, 23), Date.new(2026, 12, 14), Date.new(2026, 12, 21) ], starts.values
  end

  test "días negativos acortan la semana en curso" do
    PlanShift.call(after: Date.new(2026, 12, 7), days: -6)

    assert_equal Date.new(2026, 12, 8), plan_weeks(:s5).reload.starts_on
    assert_equal 1, plan_weeks(:s4).reload.length_in_days
  end

  test "no deja la semana en curso sin días" do
    error = assert_raises(PlanShift::Invalid) { PlanShift.call(after: Date.new(2026, 12, 9), days: -7) }

    assert_match(/S4 empieza el 7 dic/, error.message)
    assert_equal Date.new(2026, 12, 14), plan_weeks(:s5).reload.starts_on
  end

  test "en la última semana avisa de que no se puede alargar" do
    error = assert_raises(PlanShift::Invalid) { PlanShift.call(after: Date.new(2026, 12, 16), days: 3) }

    assert_equal "S5 es la última semana del plan y no se puede alargar.", error.message
  end

  test "después del plan no hay nada que mover" do
    error = assert_raises(PlanShift::Invalid) { PlanShift.call(after: Date.new(2026, 12, 21), days: 3) }

    assert_match(/No hay semanas que empiecen después del 21 dic/, error.message)
  end

  test "rechaza cero, lo que no es un número entero y más de un año" do
    [ 0, nil, 366, -10**12 ].each do |days|
      assert_raises(PlanShift::Invalid) { PlanShift.call(after: Date.new(2026, 12, 9), days:) }
    end
    assert_equal Date.new(2026, 12, 14), plan_weeks(:s5).reload.starts_on
  end

  test "la semana actual sigue a las fechas nuevas" do
    PlanShift.call(after: Date.new(2026, 12, 9), days: 3)

    assert_equal plan_weeks(:s4), PlanWeek.current(Date.new(2026, 12, 16)) # S4 se alarga hasta el 16-12
    assert_equal plan_weeks(:s5), PlanWeek.current(Date.new(2026, 12, 17))
  end
end
