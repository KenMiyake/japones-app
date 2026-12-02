# typed: false

require "test_helper"

class PlanShiftsControllerTest < ActionDispatch::IntegrationTest
  def shift(**params)
    post plan_shift_path, params: { plan_shift: { after: "2026-12-09", direction: "behind", days: "3" }.merge(params) }
  end

  test "el plan ofrece el formulario por fecha, con hoy por defecto y oculto en el móvil" do
    travel_to Date.new(2026, 12, 9) do
      get plan_weeks_path
    end

    assert_select "details#plan_shift[class~='max-lg:hidden'] form[action=?]", plan_shift_path do
      assert_select "input[type=date][name=?][value=?]", "plan_shift[after]", "2026-12-09"
      assert_select "select[name=?]", "plan_shift[direction]"
      assert_select "input[name=?]", "plan_shift[days]"
      assert_select "tr[data-plan-shift-target=row]", 3
    end
  end

  test "me atrasé: corre lo que empieza después de la fecha y vuelve al plan" do
    shift

    assert_redirected_to plan_weeks_path
    assert_equal "Plan desplazado +3 días: S5 y siguientes.", flash[:notice]
    assert_equal Date.new(2026, 12, 17), plan_weeks(:s5).reload.starts_on
    assert_equal Date.new(2026, 12, 7), plan_weeks(:s4).reload.starts_on
  end

  test "me adelanté: resta los días" do
    shift(direction: "ahead", days: "1")

    assert_equal "Plan desplazado -1 día: S5 y siguientes.", flash[:notice]
    assert_equal Date.new(2026, 12, 13), plan_weeks(:s5).reload.starts_on
  end

  test "si dejaría la semana en curso sin días, avisa y no cambia nada" do
    shift(direction: "ahead", days: "7")

    assert_redirected_to plan_weeks_path
    assert_match(/no puede empezar/, flash[:alert])
    assert_equal Date.new(2026, 12, 14), plan_weeks(:s5).reload.starts_on
  end

  test "rechaza una fecha o unos días no válidos" do
    shift(after: "mañana")
    assert_equal "Indica una fecha válida.", flash[:alert]

    shift(days: "2.5")
    assert_equal "Indica un número de días distinto de cero.", flash[:alert]

    shift(days: "0x10")
    assert_equal "Indica un número de días distinto de cero.", flash[:alert]
  end

  test "los días se leen en base 10" do
    shift(days: "010")

    assert_equal Date.new(2026, 12, 24), plan_weeks(:s5).reload.starts_on
  end

  test "rechaza una dirección desconocida" do
    shift(direction: "sideways")

    assert_equal "Indica si te atrasaste o te adelantaste.", flash[:alert]
    assert_equal Date.new(2026, 12, 14), plan_weeks(:s5).reload.starts_on
  end
end
