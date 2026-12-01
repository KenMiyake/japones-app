# typed: false

module Srs
  # Deshace el último repaso (el más reciente de todos): la tarjeta vuelve al estado anterior.
  class ReviewUndosController < ApplicationController
    include ReturnTo

    def create
      review = Review.order(:reviewed_at, :id).last
      if review
        Scheduler.new.undo!(review.card)
        redirect_to return_path, notice: "Repaso deshecho.", status: :see_other
      else
        redirect_to return_path, alert: "No hay repasos para deshacer.", status: :see_other
      end
    end
  end
end
