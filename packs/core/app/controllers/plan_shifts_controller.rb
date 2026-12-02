# typed: true

# "Me atrasé / adelanté N días": desplaza el plan a partir de una fecha (ver PlanShift).
class PlanShiftsController < ApplicationController
  DIRECTIONS = { "behind" => 1, "ahead" => -1 }.freeze

  def create
    after = Date.iso8601(shift_params[:after].to_s)
    sign = DIRECTIONS[shift_params[:direction].to_s]
    return redirect_to(plan_weeks_path, alert: "Indica si te atrasaste o te adelantaste.", status: :see_other) unless sign

    days = T.let(Integer(shift_params[:days].to_s, 10, exception: false), T.nilable(Integer))
    moved = PlanShift.call(after:, days: days && (sign * days))

    redirect_to plan_weeks_path, notice: notice(moved, sign * T.must(days)), status: :see_other
  rescue Date::Error
    redirect_to plan_weeks_path, alert: "Indica una fecha válida.", status: :see_other
  rescue PlanShift::Invalid => e
    redirect_to plan_weeks_path, alert: e.message, status: :see_other
  end

  private

  def shift_params
    params.expect(plan_shift: %i[after direction days])
  end

  def notice(moved, days)
    amount = "#{format('%+d', days)} #{days.abs == 1 ? 'día' : 'días'}"
    "Plan desplazado #{amount}: #{moved.first&.code} y siguientes."
  end
end
