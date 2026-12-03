# typed: false

module KanjiStudy
  module KanjisHelper
    # Lectura en tinta plena, con el okurigana en gris (た·べる). Todas se leen igual de bien:
    # si la enseña Minna o no queda en el title (atenuarlas las hacía parecer deshabilitadas).
    def reading_tag(reading)
      tag.span(class: "whitespace-nowrap text-sumi",
               title: (reading.taught? ? "La enseña Minna" : "No la enseña Minna")) do
        safe_join([ reading.kana, (tag.span("·#{reading.okurigana}", class: "text-nezumi") if reading.okurigana.present?) ].compact)
      end
    end

    # Avisos de la ficha pequeña (punto ocre): lo que le falta a un kanji que sí tiene significado.
    # La falta de significado ya se ve («—») y la de mnemotecnia es la norma, así que no se avisan.
    def tile_warnings(kanji)
      return [] if kanji.meaning_es.blank?

      (kanji.missing_fields & %i[readings lesson]).map { |field| t("kanji_study.missing_fields.#{field}") }
    end

    # Opciones del filtro por estado de la lista de kanji. Pendientes es edición: no en el móvil.
    def kanji_status_filters
      [ [ "Todos", nil ], [ "Sabidos", "known" ], [ "Pendientes", "pending" ], [ "Difíciles", "difficult" ] ]
    end

    # Segmento de un control segmentado o filtro (estado de la lista, modo de práctica, resumen
    # de Distinguir). El activo se distingue con fondo, peso y un borde fino de tinta.
    def segment_class(active, extra = nil)
      [ "rounded px-3 py-1 text-sm transition-colors duration-200 motion-reduce:transition-none",
        active ? "bg-sumi/10 font-semibold text-sumi ring-1 ring-sumi/40" : "text-nezumi hover:text-sumi", extra ]
    end

    def missing_field_badges(kanji)
      safe_join(kanji.missing_fields.map { |field| badge(t("kanji_study.missing_fields.#{field}"), tone: :warning) }, " ")
    end

    def plan_week_options
      PlanWeek.ordered.map { |week| [ "#{week.code} · #{week.lessons_label}", week.id ] }
    end

    def lesson_options
      Lesson.ordered.map { |lesson| [ [ lesson.code, lesson.title ].compact.join(" · "), lesson.id ] }
    end

    # Para filtrar por lección: el valor es el número (7), no el id.
    def lesson_number_options
      Lesson.ordered.map { |lesson| [ [ lesson.code, lesson.title ].compact.join(" · "), lesson.number ] }
    end

    def reading_kind_options
      KanjiReading.kinds.keys.map { |kind| [ t("kanji_study.reading_kinds.#{kind}"), kind ] }
    end
  end
end
