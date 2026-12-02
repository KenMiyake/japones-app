# typed: false

module Srs
  # Deshace un repaso: la tarjeta vuelve al estado anterior.
  #
  # - Sin parámetros (/review): el último repaso de todos.
  # - Con `review` (otra página, como una lección): el repaso que esa página ofreció deshacer,
  #   como id firmado (Srs::LastReviewComponent). No se puede deshacer un repaso cualquiera
  #   cambiando el parámetro, y solo si sigue siendo el último de su tarjeta (deshacer uno
  #   anterior dejaría la tarjeta en un estado que nunca tuvo).
  class ReviewUndosController < ApplicationController
    include ReturnTo

    def create
      review = params[:review].present? ? Review.find_signed(params[:review], purpose: Review::UNDO_PURPOSE) : Review.order(:reviewed_at, :id).last
      if review && review == review.card.reviews.last
        Scheduler.new.undo!(review.card)
        redirect_to return_path, notice: "Repaso deshecho.", status: :see_other
      else
        redirect_to return_path, alert: "No hay repasos para deshacer.", status: :see_other
      end
    end
  end
end
