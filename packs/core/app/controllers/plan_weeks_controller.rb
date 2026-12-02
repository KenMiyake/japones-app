# typed: true

class PlanWeeksController < ApplicationController
  def index
    @plan_weeks = PlanWeek.ordered_with_ends
  end

  def show
    @plan_week = PlanWeek.find_by!(code: params[:id])
    @lessons = @plan_week.lessons
  end
end
