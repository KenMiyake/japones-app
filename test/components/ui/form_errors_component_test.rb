# typed: true

require "test_helper"

module Ui
  class FormErrorsComponentTest < ViewComponent::TestCase
    test "lista los errores sin repetir" do
      word = KanjiStudy::Word.new
      word.validate
      word.errors.add(:text, :blank)

      render_inline FormErrorsComponent.new(record: word)

      assert_selector "[role=alert] li", count: word.errors.full_messages.uniq.size
    end

    test "sin errores no muestra nada" do
      render_inline FormErrorsComponent.new(record: KanjiStudy::Word.new)

      assert_no_selector "[role=alert]"
    end
  end
end
