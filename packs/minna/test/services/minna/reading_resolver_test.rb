# typed: true

require "test_helper"

module Minna
  class ReadingResolverTest < ActiveSupport::TestCase
    setup do
      @resolver = ReadingResolver.new(kun_lookup: ->(kanji, okurigana) { "か" if kanji == "貸" && okurigana == "す" })
    end

    test "usa la furigana entre corchetes" do
      assert_equal [ "お土産", "おみやげ" ], @resolver.resolve("お土産[みやげ]")
      assert_equal [ "電子マネー", "でんしマネー" ], @resolver.resolve("電子[でんし]マネー")
    end

    test "la kana sola es su propia lectura" do
      assert_equal [ "スマホ", "スマホ" ], @resolver.resolve("スマホ")
    end

    test "deduce kanji + okurigana con una lectura kun" do
      assert_equal [ "貸す", "かす" ], @resolver.resolve("貸す")
    end

    test "con un comienzo conocido, la furigana cubre solo la parte nueva" do
      @resolver.resolve("送料[そうりょう]")

      assert_equal [ "送料無料", "そうりょうむりょう" ], @resolver.resolve("送料無料[むりょう]")
    end

    test "recuerda las lecturas para los términos siguientes" do
      @resolver.resolve("現金[げんきん]")

      assert_equal [ "現金", "げんきん" ], @resolver.resolve("現金")
    end

    test "sin forma de deducirla, la lectura queda vacía" do
      assert_equal [ "PC", nil ], @resolver.resolve("PC")
      assert_equal [ "料理", nil ], @resolver.resolve("料理")
      assert_equal [ "LINEする", nil ], @resolver.resolve("LINEする")
    end

    test "por defecto busca la lectura kun en kanji_study" do
      assert_equal "た", ReadingResolver.registered_kun("食", "べる")
    end
  end
end
