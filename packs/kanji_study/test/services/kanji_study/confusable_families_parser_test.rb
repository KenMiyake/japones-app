# typed: false

require "test_helper"

module KanjiStudy
  class ConfusableFamiliesParserTest < ActiveSupport::TestCase
    FILE = Rails.root.join("packs/kanji_study/test/fixtures/files/guide/kanji/metodo.md")

    test "lee las familias del §5, solo del apartado de pares" do
      assert_equal [ %w[人 食], %w[間 人 聞], %w[食 飯], %w[貸 借], %w[休 体] ],
                   ConfusableFamiliesParser.parse_file(FILE)
    end

    test "falla si no encuentra el apartado" do
      assert_raises(ArgumentError) { ConfusableFamiliesParser.new("## 5. Tus tarjetas\n\nNada.\n").parse }
    end
  end
end
