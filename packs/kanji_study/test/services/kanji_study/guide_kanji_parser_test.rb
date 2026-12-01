# typed: false

require "test_helper"

module KanjiStudy
  class GuideKanjiParserTest < ActiveSupport::TestCase
    FILE = Rails.root.join("packs/kanji_study/test/fixtures/files/guide/kanji/anki/kanji.txt")

    setup do
      @rows = GuideKanjiParser.parse_file(FILE).rows.index_by(&:character)
    end

    test "lee una fila por kanji, saltando las cabeceras de Anki" do
      assert_equal %w[人 食 間 貸 借 本], @rows.keys
    end

    test "lee los campos por el nombre de su columna" do
      hito = @rows["人"]
      assert_equal "ser humano", hito.keyword
      assert_equal "日本人", hito.anchor_word
      assert_equal "にほんじん", hito.anchor_reading
      assert_equal "私は日本人じゃありません。", hito.sentence
      assert_equal "私は日本＿じゃありません。", hito.cloze
      assert_equal "No soy japonés.", hito.translation
      assert_equal "ジン、ニン", hito.on_text
      assert_equal "ひと", hito.kun_text
      assert_equal 8, hito.lesson_number
      assert_equal [ "間" ], hito.similar
    end

    test "las comillas son parte del texto y los campos vacíos quedan en nil" do
      assert_equal "Como en el comedor. (\"casual\")", @rows["食"].translation
      assert_equal "Una historia de la guía", @rows["食"].story
      assert_nil @rows["間"].sentence
      assert_nil @rows["人"].story
      assert_empty @rows["本"].similar
    end

    test "acepta saltos de línea de Windows" do
      columns = GuideKanjiParser::COLUMNS.keys.join("\t")
      values = [ "休", "descansar", "", "", "", "", "", "", "キュウ", "やす(む)", "L04", "" ].join("\t")
      rows = GuideKanjiParser.new("#separator:tab\r\n#columns:#{columns}\r\n#{values}\r\n").parse.rows

      assert_equal [ "休" ], rows.map(&:character)
      assert_equal "やす(む)", rows.first.kun_text
      assert_equal 4, rows.first.lesson_number
    end

    test "falla si falta una columna" do
      error = assert_raises(ArgumentError) { GuideKanjiParser.new("#columns:Kanji\tClave\n人\tpersona\n").parse }
      assert_match "Frase", error.message
    end
  end
end
