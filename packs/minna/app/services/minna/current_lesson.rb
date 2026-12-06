# typed: true

module Minna
  # La lección que toca (decisión de Ken, 6 de diciembre: calendario ajustado a lo hecho).
  # La primera lección sin hacer a partir de la primera lección de la semana actual del plan;
  # fuera del calendario, la primera sin hacer del libro. Si se adelanta, avanza sola; si todo
  # está hecho, no hay ninguna.
  class CurrentLesson
    def self.call(today: Date.current, now: Time.current)
      new(today:, now:).call
    end

    def initialize(today:, now:)
      @today = today
      @now = now
    end

    def call
      week = PlanWeek.current(@today)
      lessons = ::Lesson.ordered
      lessons = lessons.where(number: week.first_lesson..) if week
      with_content = LessonSection.distinct.pluck(:lesson_id).to_set
      lessons.each do |lesson|
        progress = LessonProgress.new(lesson, now: @now, content: with_content.include?(lesson.id))
        return progress unless progress.done?
      end
      nil
    end
  end
end
