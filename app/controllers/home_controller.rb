# typed: true

# Inicio (ADR 0009, ficha 0009): el repaso de hoy como única acción principal, la lección que
# toca con sus accesos y el avance del libro.
class HomeController < ApplicationController
  def show
    @review_counts = Srs::ReviewQueue.new.counts
    @difficult_count = KanjiStudy::DifficultKanjis.new.count
    @current = helpers.current_lesson_progress
    @book = Minna::BookProgress.new(Book::MINNA_I)
  end
end
