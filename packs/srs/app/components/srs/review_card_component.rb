# typed: true

module Srs
  # Una tarjeta en repaso: el anverso, "Mostrar respuesta" y, al girarla, el reverso y las
  # cuatro respuestas con el intervalo que daría cada una. Las caras las dibuja el componente
  # del dominio (Srs::CardFaces). Teclado: espacio gira, 1–4 responde.
  #
  #   render Srs::ReviewCardComponent.new(card:, return_to: lesson_path(lesson, tab: "tarjetas", anchor: "tarjetas"))
  #
  # return_to: a dónde volver después de responder (por defecto, /review).
  # standalone: la tarjeta es lo único de la página (/review). En el móvil la barra de
  # acciones queda fija abajo (quien lo active deja espacio al final de la página) y el
  # teclado actúa en toda la ventana. Sin él (la tarjeta dentro de otra página, como una
  # lección), la barra va en línea y el teclado solo actúa con la tarjeta enfocada, para que
  # la barra espaciadora siga desplazando la página.
  #
  # Tamaño: con standalone la tarjeta es protagonista (min-h-[22rem] y el kanji a unos 10rem).
  # El raíz lleva data-standalone y la clase group/review: las caras de cada dominio crecen
  # con la variante group-data-standalone/review:, así que dentro de una lección (sin
  # standalone) conservan su tamaño normal.
  class ReviewCardComponent < ApplicationComponent
    RATINGS = Scheduler::RATINGS.keys.freeze
    RATING_STYLES = {
      "again" => "border-shu/40 text-shu hover:bg-shu/[0.06]",
      "hard" => "border-kincha/40 text-kincha hover:bg-kincha/[0.06]",
      "good" => "border-matcha/50 text-matcha hover:bg-matcha/[0.07]",
      "easy" => "border-sumi/30 text-sumi hover:bg-sumi/[0.05]"
    }.freeze

    def initialize(card:, return_to: nil, standalone: false, now: Time.current, scheduler: Scheduler.new)
      @card = card
      @return_to = return_to
      @standalone = standalone
      @now = now
      @scheduler = scheduler
    end

    private

    attr_reader :card, :return_to

    def faces
      CardFaces.component_for(card)
    end

    def previews
      @previews ||= @scheduler.preview(card, now: @now)
    end

    # Cuánto falta para la próxima vez con cada respuesta: "1 min", "10 min", "3 d", "2 meses".
    def interval_label(due_at)
      seconds = (due_at - @now).to_i
      if seconds < 1.hour
        "#{[ (seconds / 60.0).round, 1 ].max} min"
      elsif seconds < 1.day
        "#{(seconds / 3600.0).round} h"
      elsif seconds < 30.days
        "#{(seconds / 86_400.0).round} d"
      elsif seconds < 365.days
        "#{(seconds / 2_592_000.0).round(1).to_s.delete_suffix('.0')} meses"
      else
        "#{(seconds / 31_536_000.0).round(1).to_s.delete_suffix('.0')} años"
      end
    end

    STICKY_BAR = "max-sm:fixed max-sm:inset-x-0 max-sm:bottom-0 max-sm:z-20 max-sm:border-t max-sm:border-sumi/15 "                  "max-sm:bg-washi/95 max-sm:px-4 max-sm:pt-3 max-sm:pb-[max(0.75rem,env(safe-area-inset-bottom))] "                  "max-sm:backdrop-blur"

    def action_bar_class
      @standalone ? STICKY_BAR : "max-sm:mt-4"
    end

    FOCUS_RING = "outline-none focus-visible:ring-2 focus-visible:ring-shu/40 " \
                 "focus-visible:ring-offset-4 focus-visible:ring-offset-washi"

    # Sola en la página, escucha el teclado de toda la ventana. Dentro de otra página se
    # puede enfocar (con Tab o al tocarla) y solo entonces escucha el teclado.
    def root_attributes
      base = { id: dom_id(card), class: "review-card group/review" }
      if @standalone
        base.merge(data: { controller: "reveal", action: "keydown@window->reveal#key", standalone: "" })
      else
        base.merge(class: "review-card group/review #{FOCUS_RING}", tabindex: 0, aria: { label: "Tarjeta de repaso" },
                   data: { controller: "reveal", action: "keydown->reveal#key" })
      end
    end

    def front_class
      @standalone ? "min-h-48 sm:min-h-[22rem]" : "min-h-48 sm:min-h-56"
    end

    # Dentro de otra página, la respuesta vuelve a esa misma página como un refresco
    # (visita "replace" de Turbo): con <%= turbo_refreshes_with scroll: :preserve %> en la
    # página, no se pierde la posición de la tarjeta.
    def answer_form_data
      @standalone ? {} : { turbo_action: "replace" }
    end

    def state_label
      t("srs.states.#{card.state}")
    end
  end
end
