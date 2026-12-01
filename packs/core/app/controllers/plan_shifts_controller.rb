# typed: true

# Desplaza el plan desde una semana: ver PlanShift.
class PlanShiftsController < ApplicationController
  def create
    week = PlanWeek.find_by!(code: shift_params[:from])
    days = Integer(shift_params[:days].to_s, exception: false)
    PlanShift.call(from: week, days:)

    redirect_to plan_weeks_path, notice: "Plan desplazado #{format('%+d', days)} #{days.to_i.abs == 1 ? 'día' : 'días'} desde #{week.code}.",
                                 status: :see_other
  rescue PlanShift::Invalid => e
    redirect_to plan_weeks_path, alert: e.message, status: :see_other
  end

  private

  def shift_params
    params.expect(plan_shift: %i[from days])
  end
end
