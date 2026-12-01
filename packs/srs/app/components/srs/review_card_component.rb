# typed: true

module Srs
  # Una tarjeta en repaso: el anverso, "Mostrar respuesta" y, al girarla, el reverso y las
  # cuatro respuestas con el intervalo que daría cada una. Las caras las dibuja el componente
  # del dominio (Srs::CardFaces). Teclado: espacio gira, 1–4 responde.
  #
  #   render Srs::ReviewCardComponent.new(card:, return_to: lesson_path(lesson))
  #
  # return_to: a dónde volver después de responder (por defecto, /review).
  class ReviewCardComponent < ApplicationComponent
    RATINGS = Scheduler::RATINGS.keys.freeze
    RATING_STYLES = {
      "again" => "border-shu/40 text-shu hover:bg-shu/[0.06]",
      "hard" => "border-kincha/40 text-kincha hover:bg-kincha/[0.06]",
      "good" => "border-matcha/50 text-matcha hover:bg-matcha/[0.07]",
      "easy" => "border-sumi/30 text-sumi hover:bg-sumi/[0.05]"
    }.freeze

    def initialize(card:, return_to: nil, now: Time.current, scheduler: Scheduler.new)
      @card = card
      @return_to = return_to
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

    def state_label
      t("srs.states.#{card.state}")
    end
  end
end
