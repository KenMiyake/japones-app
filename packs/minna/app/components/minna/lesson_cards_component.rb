# typed: true

module Minna
  # El contenido de la pestaña "Tarjetas" de una lección: un resumen corto y la siguiente
  # tarjeta pendiente (Minna::LessonCards), que se valora ahí mismo con
  # Srs::ReviewCardComponent y vuelve a la pestaña. Sin tarjetas pendientes, "Todo al día".
  # Debajo, el último repaso de la lección con «Deshacer» (solo deshace repasos de esta
  # lección). Sin tarjetas, no se muestra. La vista de la lección pone la pestaña y el título.
  #
  #   render Minna::LessonCardsComponent.new(cards: Minna::LessonCards.new(lesson))
  class LessonCardsComponent < ApplicationComponent
    ANCHOR = "tarjetas"
    TITLE = "Tarjetas"

    def initialize(cards:)
      @cards = cards
    end

    def render?
      @cards.any?
    end

    private

    attr_reader :cards

    # Turbo pierde el ancla al seguir la redirección: ?tab= deja abierta la pestaña.
    def return_to
      helpers.lesson_path(cards.lesson, tab: ANCHOR, anchor: ANCHOR)
    end

    # [[etiqueta, número], …]; las vencidas solo si hay.
    def summary
      counts = cards.counts
      [ ([ "Vencidas", counts[:due] ] if counts[:due].positive?),
        [ "Nuevas", counts[:new] ], [ "Aprendiendo", counts[:learning] ], [ "Al día", counts[:review] ] ].compact
    end

    def next_due_label
      due_at = cards.next_due_at or return
      if due_at.to_date == Date.current
        "La próxima vuelve hoy a las #{l(due_at, format: '%H:%M')}."
      else
        "La próxima vuelve el #{l(due_at.to_date, format: :long)}."
      end
    end
  end
end
