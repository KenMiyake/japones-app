# typed: false

require "test_helper"

module Minna
  class GrammarSectionTest < ActiveSupport::TestCase
    test "paragraphs separa el texto en bloques y conserva los saltos de línea de cada uno" do
      section = GrammarSection.new(body: "### N1 は N2 です\n\n1. わたしは マイク です。\n2. かれは がくせい です。\n\n\n")

      assert_equal [ "### N1 は N2 です", "1. わたしは マイク です。\n2. かれは がくせい です。" ], section.paragraphs
    end

    test "paragraphs sin texto es una lista vacía" do
      assert_empty GrammarSection.new.paragraphs
    end
  end
end
