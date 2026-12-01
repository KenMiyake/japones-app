# typed: false

require "test_helper"

class PlanShiftsControllerTest < ActionDispatch::IntegrationTest
  test "el plan ofrece el formulario para desplazarlo, oculto en el móvil" do
    get plan_weeks_path

    assert_select "details#plan_shift[class~='max-lg:hidden'] form[action=?]", plan_shift_path do
      assert_select "select[name=?] option", "plan_shift[from]", 3
      assert_select "input[name=?]", "plan_shift[days]"
    end
  end

  test "desplaza desde la semana elegida y vuelve al plan" do
    post plan_shift_path, params: { plan_shift: { from: "S4", days: "7" } }

    assert_redirected_to plan_weeks_path
    assert_equal "Plan desplazado +7 días desde S4.", flash[:notice]
    assert_equal Date.new(2026, 12, 14), plan_weeks(:s4).reload.starts_on
    assert_equal Date.new(2026, 11, 16), plan_weeks(:s1).reload.starts_on
  end

  test "si desordenaría el plan, avisa y no cambia nada" do
    post plan_shift_path, params: { plan_shift: { from: "S4", days: "-30" } }

    assert_redirected_to plan_weeks_path
    assert_match(/no puede empezar/, flash[:alert])
    assert_equal Date.new(2026, 12, 7), plan_weeks(:s4).reload.starts_on
  end

  test "rechaza un número de días que no es entero" do
    post plan_shift_path, params: { plan_shift: { from: "S4", days: "2.5" } }

    assert_equal "Indica un número de días distinto de cero.", flash[:alert]
  end

  test "una semana inexistente responde 404" do
    post plan_shift_path, params: { plan_shift: { from: "S99", days: "7" } }

    assert_response :not_found
  end
end
