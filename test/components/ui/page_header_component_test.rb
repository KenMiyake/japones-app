# typed: true

require "test_helper"

module Ui
  class PageHeaderComponentTest < ViewComponent::TestCase
    test "muestra kanji, lectura, título y bajada" do
      render_inline PageHeaderComponent.new(kanji: "計画", reading: "けいかく", title: "Plan", subtitle: "Ocho semanas")

      assert_selector "header h1", text: "Plan"
      assert_selector "header p", text: "計画"
      assert_selector "header p", text: "Ocho semanas"
    end

    test "sin bajada no deja un párrafo vacío" do
      render_inline PageHeaderComponent.new(kanji: "計画", reading: "けいかく", title: "Plan")

      assert_selector "header p", count: 1
    end
  end
end
