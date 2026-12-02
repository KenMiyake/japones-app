# typed: false

require "test_helper"

module Srs
  # Lecciones (core) hacen de repasables, con las caras genéricas.
  class ReviewsControllerTest < ActionDispatch::IntegrationTest
    setup do
      @read = Card.create!(reviewable: lessons(:l01), card_type: "read", new_rank: 1)
      @write = Card.create!(reviewable: lessons(:l01), card_type: "write", new_rank: 2)
    end

    test "muestra la próxima tarjeta y los contadores" do
      get review_path

      assert_response :success
      assert_select "#card_#{@read.id}"
      assert_select "#review_counts", /Nuevas\s*2/
    end

    test "responder guarda el repaso y vuelve a la sesión con la siguiente" do
      post review_answers_path, params: { card_id: @read.id, rating: "good" }

      assert_redirected_to review_path
      assert_equal "learning", @read.reload.state
      assert_equal 1, @read.reviews.count

      follow_redirect!
      assert_select "#card_#{@write.id}"
    end

    test "con return_to vuelve a esa página de la app, pero no a otro sitio" do
      post review_answers_path, params: { card_id: @read.id, rating: "good", return_to: "/lessons/L01#tarjetas" }
      assert_equal "http://www.example.com/lessons/L01#tarjetas", response.location

      post review_answers_path, params: { card_id: @write.id, rating: "good", return_to: "https://example.com/x" }
      assert_redirected_to review_path
    end

    test "una respuesta desconocida no se guarda" do
      post review_answers_path, params: { card_id: @read.id, rating: "perfecto" }

      assert_response :unprocessable_content
      assert_equal 0, Review.count
    end

    test "deshacer devuelve la tarjeta a su estado anterior" do
      post review_answers_path, params: { card_id: @read.id, rating: "again" }

      post review_undo_path

      assert_redirected_to review_path
      assert_equal "new", @read.reload.state
      assert_equal 0, Review.count
    end

    test "deshacer un repaso ofrecido (id firmado) deshace solo ese y vuelve a return_to" do
      post review_answers_path, params: { card_id: @read.id, rating: "good" }
      offered = @read.reviews.last
      post review_answers_path, params: { card_id: @write.id, rating: "good" } # el último global

      post review_undo_path, params: { review: offered.signed_id(purpose: Review::UNDO_PURPOSE), return_to: "/lessons/L01#tarjetas" }

      assert_equal "http://www.example.com/lessons/L01#tarjetas", response.location
      assert_equal "new", @read.reload.state
      assert_equal "learning", @write.reload.state
    end

    test "no se puede deshacer un repaso por su id sin firmar ni uno que ya no es el último de su tarjeta" do
      post review_answers_path, params: { card_id: @read.id, rating: "again" }
      first = @read.reviews.last

      post review_undo_path, params: { review: first.id }
      assert_equal 1, Review.count, "un id sin firmar no vale"

      post review_answers_path, params: { card_id: @read.id, rating: "good" }
      post review_undo_path, params: { review: first.signed_id(purpose: Review::UNDO_PURPOSE) }
      assert_equal 2, Review.count, "ya no es el último repaso de la tarjeta"
      assert_equal "No hay repasos para deshacer.", flash[:alert]
    end

    test "sin nada pendiente dice que está listo por hoy" do
      Card.delete_all

      get review_path

      assert_select "p", "Listo por hoy."
    end
  end
end
