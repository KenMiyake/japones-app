# typed: true

require "test_helper"

module Ui
  class BadgeComponentTest < ViewComponent::TestCase
    test "muestra el texto con el tono pedido" do
      render_inline BadgeComponent.new("provisional", tone: :warning)

      assert_selector "span.text-kincha", text: "provisional"
    end

    test "un tono desconocido es un error" do
      assert_raises(ArgumentError) { BadgeComponent.new("x", tone: :rosa) }
    end
  end
end
