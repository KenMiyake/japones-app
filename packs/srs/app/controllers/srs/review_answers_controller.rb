# typed: false

module Srs
  # Guarda la respuesta a una tarjeta y vuelve a la sesión (o a return_to, p. ej. una lección).
  class ReviewAnswersController < ApplicationController
    include ReturnTo

    def create
      card = Card.find(params.expect(:card_id))
      rating = params.expect(:rating)
      return head :unprocessable_content unless Scheduler::RATINGS.key?(rating)

      Scheduler.new.review!(card, rating)
      redirect_to return_path, status: :see_other
    end
  end
end
