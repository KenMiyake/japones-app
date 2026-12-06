# typed: true

module Minna
  class LessonsController < ApplicationController
    def index
      @lessons = ::Lesson.ordered
      @section_counts = LessonSection.group(:lesson_id).count
    end

    def show
      @lesson = ::Lesson.find_by_code!(params[:id])
      @sections = LessonSection.of_lesson(@lesson).ordered.includes(:sectionable)
      @lesson_cards = LessonCards.new(@lesson)
      @progress = LessonProgress.new(@lesson, content: @sections.any?, cards: @lesson_cards)
    end
  end
end
