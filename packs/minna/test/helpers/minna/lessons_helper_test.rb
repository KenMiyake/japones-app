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

    test "con kana en medio, un ruby por tramo de kanji" do
      assert_equal "<ruby>食<rt>た</rt></ruby>べ<ruby>物<rt>もの</rt></ruby>", furigana("食べ物[たべもの]")
    end

    test "el kana inicial queda fuera del ruby y no se repite" do
      assert_equal "お<ruby>父<rt>とう</rt></ruby>さん", furigana("お父さん[おとうさん]")
    end

    test "las partículas de alrededor no entran en el ruby" do
      assert_equal "<ruby>日本語<rt>にほんご</rt></ruby>は", furigana("日本語は[にほんご]")
      assert_equal "これは<ruby>私<rt>わたし</rt></ruby>", furigana("これは私[わたし]")
    end

    test "furigana_words no parte las palabras: el salto solo cae tras 、" do
      assert_equal '<span class="whitespace-nowrap">買い物、</span><span class="whitespace-nowrap">飲み物</span>',
                   furigana_words("買い物、飲み物")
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

    test "grammar_inline convierte las negritas de la guía" do
      assert_equal "N1 <strong>は</strong> N2 です", grammar_inline("N1 **は** N2 です")
    end

    test "grammar_inline escapa cualquier otro HTML" do
      assert_equal "&lt;script&gt;alert(1)&lt;/script&gt; <strong>x</strong>", grammar_inline("<script>alert(1)</script> **x**")
    end

    test "deja igual los corchetes que no son furigana" do
      assert_equal "nota [L3]", furigana("nota [L3]")
    end
  end
end
