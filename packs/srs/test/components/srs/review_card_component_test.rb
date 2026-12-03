# typed: false

require "test_helper"

module Srs
  class ReviewCardComponentTest < ViewComponent::TestCase
    setup do
      @now = Time.zone.local(2026, 12, 1, 10)
      @card = Card.create!(reviewable: lessons(:l01), card_type: "read", new_rank: 1, due_at: @now)
    end

    test "muestra el anverso, esconde el reverso y ofrece las cuatro respuestas con su intervalo" do
      render_inline ReviewCardComponent.new(card: @card, now: @now)

      assert_selector "[data-controller=reveal]"
      assert_selector "[data-reveal-target=back][hidden]", visible: :all
      assert_selector "[data-reveal-target=answers] button", count: 4, visible: :all
      assert_selector "button[data-rating='1']", text: /Otra vez\s+1 min/, visible: :all
      assert_selector "button[data-rating='3']", text: /Bien\s+10 min/, visible: :all
    end

    test "las respuestas vuelven a return_to" do
      render_inline ReviewCardComponent.new(card: @card, now: @now, return_to: "/lessons/L01")

      assert_selector "input[name=return_to][value='/lessons/L01']", visible: :all, count: 4
    end

    test "sola en la página: barra fija en el móvil y teclado en toda la ventana" do
      render_inline ReviewCardComponent.new(card: @card, now: @now, standalone: true)

      assert_selector "[class*='max-sm:fixed']", visible: :all
      assert_selector "[data-controller=reveal][data-action='keydown@window->reveal#key']"
      assert_no_selector "[data-controller=reveal][tabindex]"
      assert_no_selector "button[data-turbo-action]", visible: :all
      assert_selector ".review-card[data-standalone]"
    end

    test "dentro de otra página: barra en línea, teclado solo con foco y vuelta sin desplazar" do
      render_inline ReviewCardComponent.new(card: @card, now: @now, return_to: "/lessons/L01#tarjetas")

      assert_no_selector "[class*='max-sm:fixed']", visible: :all
      assert_selector "[data-controller=reveal][tabindex='0'][data-action='keydown->reveal#key']"
      assert_selector "button[data-turbo-action=replace]", count: 4, visible: :all
      assert_selector "input[name=return_to][value='/lessons/L01#tarjetas']", visible: :all, count: 4
      assert_no_selector "[data-standalone]"
    end
  end
end
