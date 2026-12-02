# typed: true

# "Me atrasé / adelanté N días": desplaza el plan a partir de una fecha (ver PlanShift).
class PlanShiftsController < ApplicationController
  def create
    after = Date.iso8601(shift_params[:after].to_s)
    days = T.let(Integer(shift_params[:days].to_s, exception: false), T.nilable(Integer))
    days = -days if days && shift_params[:direction] == "ahead"
    moved = PlanShift.call(after:, days:)

    redirect_to plan_weeks_path, notice: notice(moved, T.must(days)), status: :see_other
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
