# typed: true

module Minna
  # Dar una lección por hecha a mano, o deshacerlo: POST / DELETE /lessons/L05/completion.
  class LessonCompletionsController < ApplicationController
    def create
      lesson.update!(completed_at: Time.current)
      redirect_to lesson_path(lesson), notice: "#{lesson.code} marcada como hecha.", status: :see_other
    end

    def destroy
      lesson.update!(completed_at: nil)
      redirect_to lesson_path(lesson), notice: "#{lesson.code} ya no está marcada como hecha.", status: :see_other
    end

    private

    def lesson
      @lesson ||= ::Lesson.find_by_code!(params[:lesson_id])
    end
  end
end
