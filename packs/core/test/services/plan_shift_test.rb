# typed: false

require "test_helper"

class PlanShiftTest < ActiveSupport::TestCase
  # Fixtures: S1 16-11, S4 07-12, S5 14-12
  def starts
    PlanWeek.ordered.pluck(:code, :starts_on).to_h
  end

  test "mueve la semana elegida y las siguientes, sin tocar las anteriores" do
    moved = PlanShift.call(from: plan_weeks(:s4), days: 7)

    assert_equal %w[S4 S5], moved.map(&:code)
    assert_equal({ "S1" => Date.new(2026, 11, 16), "S4" => Date.new(2026, 12, 14), "S5" => Date.new(2026, 12, 21) },
                 starts)
  end

  test "acepta días negativos" do
    PlanShift.call(from: plan_weeks(:s4), days: -3)

    assert_equal({ "S1" => Date.new(2026, 11, 16), "S4" => Date.new(2026, 12, 4), "S5" => Date.new(2026, 12, 11) },
                 starts)
  end

  test "desde la primera semana mueve todo el plan" do
    PlanShift.call(from: plan_weeks(:s1), days: -1)

    assert_equal [ Date.new(2026, 11, 15), Date.new(2026, 12, 6), Date.new(2026, 12, 13) ], starts.values
  end

  test "no deja que la semana empiece antes o a la vez que la anterior" do
    error = assert_raises(PlanShift::Invalid) { PlanShift.call(from: plan_weeks(:s4), days: -21) }

    assert_match(/S1 empieza el 16 nov/, error.message)
    assert_equal Date.new(2026, 12, 7), plan_weeks(:s4).reload.starts_on
    assert_equal Date.new(2026, 12, 14), plan_weeks(:s5).reload.starts_on
  end

  test "rechaza cero o un valor que no es un número entero" do
    [ 0, nil ].each do |days|
      assert_raises(PlanShift::Invalid) { PlanShift.call(from: plan_weeks(:s4), days:) }
    end
  end

  test "rechaza desplazamientos de más de un año" do
    assert_raises(PlanShift::Invalid) { PlanShift.call(from: plan_weeks(:s4), days: 366) }
    assert_raises(PlanShift::Invalid) { PlanShift.call(from: plan_weeks(:s4), days: -10**12) }
    assert_equal Date.new(2026, 12, 7), plan_weeks(:s4).reload.starts_on
  end

  test "la semana actual sigue a las fechas nuevas" do
    today = Date.new(2026, 12, 9)
    assert_equal plan_weeks(:s4), PlanWeek.current(today)

    PlanShift.call(from: plan_weeks(:s4), days: 7)

    assert_equal plan_weeks(:s1), PlanWeek.current(today) # S1 se alarga hasta el 13-12
    assert_equal plan_weeks(:s4), PlanWeek.current(Date.new(2026, 12, 14))
  end
end
