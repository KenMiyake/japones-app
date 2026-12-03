# typed: true

module Srs
  # «Último: 場 · Leer · Bien [Deshacer]» para una página que repasa sus propias tarjetas (como
  # una lección): deshace justo ese repaso (con su id firmado) y vuelve a return_to.
  #
  #   render Srs::LastReviewComponent.new(review:, return_to: lesson_path(lesson, tab: "tarjetas", anchor: "tarjetas"))
  class LastReviewComponent < ApplicationComponent
    def initialize(review:, return_to:)
      @review = review
      @return_to = return_to
    end

    def render?
      !@review.nil?
    end

    def call
      tag.div(class: "mt-6 flex items-center justify-between gap-4 border-t border-sumi/15 pt-4 text-sm") do
        safe_join([ label, undo_button ])
      end
    end

    private

    def label
      tag.p(class: "text-nezumi") do
        safe_join([ "Último: ", tag.span(faces.short_label(card), class: "font-kanji text-sumi", lang: "ja"),
                    " · #{faces.type_label(card)} · #{t("srs.ratings.#{@review.rating}")}" ])
      end
    end

    # Vuelve como un refresco de Turbo (igual que las respuestas de ReviewCardComponent).
    def undo_button
      button_to "Deshacer", helpers.review_undo_path,
                params: { review: @review.signed_id(purpose: Review::UNDO_PURPOSE, expires_in: Review::UNDO_EXPIRES_IN),
                          return_to: @return_to },
                data: { turbo_action: "replace", turbo_submits_with: "Deshaciendo…" }, class: helpers.ui_button_class(:ghost, "min-h-11")
    end

    def card
      @review.card
    end

    def faces
      CardFaces.component_for(card)
    end
  end
end
