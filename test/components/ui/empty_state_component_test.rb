# typed: true

require "test_helper"

module Ui
  class EmptyStateComponentTest < ViewComponent::TestCase
    test "muestra el contenido del bloque y suma las clases extra" do
      render_inline(EmptyStateComponent.new(class: "mb-8")) { "Todavía no hay grupos." }

      assert_selector "p.border-dashed.mb-8", text: "Todavía no hay grupos."
    end
  end
end
