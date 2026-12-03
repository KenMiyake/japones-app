# typed: false

require "test_helper"

module Minna
  class LessonsHelperTest < ActionView::TestCase
    test "convierte la furigana de la guía en ruby" do
      assert_equal "お<ruby>父<rt>とう</rt></ruby>さん", furigana("お父[とう]さん")
    end

    test "con okurigana, el ruby cubre solo el kanji" do
      assert_equal "<ruby>教<rt>おし</rt></ruby>える、<ruby>練習<rt>れんしゅう</rt></ruby>",
                   furigana("教える[おしえる]、練習[れんしゅう]")
    end

    test "si la lectura no termina con el okurigana, el ruby cubre todo" do
      assert_equal "<ruby>今日は<rt>きょうわ</rt></ruby>", furigana("今日は[きょうわ]")
    end

    test "furigana_class marca solo los textos con furigana" do
      assert_equal "furigana", furigana_class("借金[しゃっきん]")
      assert_nil furigana_class("sin lectura [L3]")
    end

    test "agrupa los códigos de lección en tramos seguidos" do
      lessons = [ 8, 9, 10, 12, 14, 15 ].map { |number| ::Lesson.new(number:) }
      assert_equal "L08–L10, L12, L14–L15", lesson_code_ranges(lessons)
    end

    test "escapa el resto del texto" do
      assert_equal "&lt;b&gt; <ruby>人<rt>ひと</rt></ruby>", furigana("<b> 人[ひと]")
    end

    test "deja igual los corchetes que no son furigana" do
      assert_equal "nota [L3]", furigana("nota [L3]")
    end
  end
end
