# typed: false

module PlanWeeksHelper
  # Ruta a la página de una lección, si algún pack la ofrece (minna define lesson_path).
  # core no depende de ese pack: sin él, las lecciones de la semana se muestran sin enlace.
  def lesson_page_path(lesson)
    lesson_path(lesson) if respond_to?(:lesson_path)
  end
end
