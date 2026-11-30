# typed: true

require "test_helper"

module Ui
  class BackLinkComponentTest < ViewComponent::TestCase
    test "enlaza a la ruta con una flecha" do
      render_inline BackLinkComponent.new("Lecciones", "/lessons")

      assert_selector "nav a[href='/lessons']", text: "← Lecciones"
    end
  end
end
