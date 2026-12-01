# typed: false

module Srs
  # La sesión de repaso: la próxima tarjeta de la cola de hoy, o "listo por hoy".
  class ReviewsController < ApplicationController
    def show
      @queue = ReviewQueue.new
      @card = @queue.next_card
      @counts = @queue.counts
      @reviewed_today = @queue.reviewed_today
      @last_review = Review.includes(card: :reviewable).order(:reviewed_at, :id).last
      @next_due_at = Card.where.not(state: "new").minimum(:due_at) unless @card
    end
  end
end
