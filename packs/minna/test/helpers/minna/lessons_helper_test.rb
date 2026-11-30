# typed: false

require "test_helper"

module Minna
  class LessonsHelperTest < ActionView::TestCase
    test "convierte la furigana de la guía en ruby" do
      assert_equal "お<ruby>父<rt>とう</rt></ruby>さん", furigana("お父[とう]さん")
    end

    test "escapa el resto del texto" do
      assert_equal "&lt;b&gt; <ruby>人<rt>ひと</rt></ruby>", furigana("<b> 人[ひと]")
    end

    test "deja igual los corchetes que no son furigana" do
      assert_equal "nota [L3]", furigana("nota [L3]")
    end
  end
end
