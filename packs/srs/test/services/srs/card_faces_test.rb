# typed: false

require "test_helper"

module Srs
  class CardFacesTest < ActiveSupport::TestCase
    test "lo que no está registrado usa las caras genéricas" do
      card = Card.new(reviewable: lessons(:l01), card_type: "read")

      assert_equal CardFacesComponent, CardFaces.component_for(card)
    end

    test "cada dominio registra el componente de sus tarjetas" do
      card = Card.new(reviewable: kanjis(:taberu), card_type: "read")

      assert_equal KanjiStudy::KanjiCardFacesComponent, CardFaces.component_for(card)
      assert_includes CardFaces.registered.keys, "KanjiStudy::ConfusableGroup"
      assert_includes CardFaces.registered.keys, "KanjiStudy::Word"
    end
  end
end
