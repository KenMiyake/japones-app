# typed: false

module Srs
  # Deshace un repaso: la tarjeta vuelve al estado anterior.
  #
  # - Sin parámetros (/review): el último repaso de todos.
  # - Con `review` (otra página, como una lección): el repaso que esa página ofreció deshacer,
  #   como id firmado (Srs::LastReviewComponent). No se puede deshacer un repaso cualquiera
  #   cambiando el parámetro, y solo si sigue siendo el último de su tarjeta (deshacer uno
  #   anterior dejaría la tarjeta en un estado que nunca tuvo). Scheduler#undo! lo comprueba
  #   con la tarjeta bloqueada, así dos envíos a la vez no deshacen dos repasos.
  class ReviewUndosController < ApplicationController
    include ReturnTo

    def create
      review = review_to_undo
      if review && Scheduler.new.undo!(review.card, review:)
        redirect_to return_path, notice: "Repaso deshecho.", status: :see_other
      else
        redirect_to return_path, alert: "No hay repasos para deshacer.", status: :see_other
      end
    end

    private

    def review_to_undo
      if params[:review].present?
        Review.find_signed(params[:review], purpose: Review::UNDO_PURPOSE)
      else
        Review.order(:reviewed_at, :id).last
      end
    end
  end
end
