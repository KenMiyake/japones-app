# typed: true

require "test_helper"

module Ui
  class SectionTitleComponentTest < ViewComponent::TestCase
    test "es un h2 con las clases extra" do
      render_inline SectionTitleComponent.new("Mnemotecnia", class: "mb-3")

      assert_selector "h2.mb-3", text: "Mnemotecnia"
    end
  end
end
