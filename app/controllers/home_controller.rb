# typed: true

# Inicio: un saludo (おかえり), el repaso de hoy (con un aviso de los kanji que se resisten)
# y un acceso a la semana actual.
class HomeController < ApplicationController
  def show
    @current_week = PlanWeek.current
    @next_week = PlanWeek.where(starts_on: Date.current..).ordered.first unless @current_week
    @review_counts = Srs::ReviewQueue.new.counts
    @difficult_count = KanjiStudy::DifficultKanjis.new.count
  end
end
