# typed: false

require "test_helper"

module Minna
  class ImporterTest < ActiveSupport::TestCase
    GUIDE = Rails.root.join("packs/minna/test/fixtures/files/guide")

    setup do
      @lesson = lessons(:l08)
    end

    def import
      Importer.call(source_dir: GUIDE)
    end

    def section(key)
      LessonSection.find_by!(lesson: @lesson, key:).sectionable
    end

    test "crea las secciones de la lección, en orden, y le pone título" do
      result = import

      assert_equal [ "L08" ], result.lessons
      assert_equal %w[kanji vocabulary checklist grammar map], LessonSection.of_lesson(@lesson).ordered.pluck(:key)
      assert_equal "Prueba de importación", @lesson.reload.title
    end

    test "importa la gramática (§2) y no pisa la que ya se editó" do
      import
      assert_includes section("grammar").body, "この 本は おもしろいです。"

      section("grammar").update!(body: "Editada en la app")
      import
      assert_equal "Editada en la app", section("grammar").reload.body
    end

    test "importa el mapa (§1) y no pisa el estado que se cambió en la app" do
      import
      map = section("map")
      assert_equal "Adjetivos y cómo describir cosas.", map.summary
      assert_equal [ "Describir un objeto con un adjetivo.", "Negar un adjetivo い." ], map.goals
      assert_equal %w[green yellow red], map.points.map(&:status)
      assert_equal "dices いじゃない", map.points.second.note

      map.points.first.update!(status: "yellow")
      import
      assert_equal %w[yellow yellow red], map.reload.points.map(&:status)
      assert_equal 3, map.points.count
    end

    test "las entradas de kanji se enlazan con los kanji que existen" do
      import
      entries = section("kanji").entries.index_by(&:character)

      assert_equal %w[人 食 貸 借], section("kanji").entries.map(&:character)
      assert_equal kanjis(:hito), entries["人"].kanji
      assert_nil entries["貸"].kanji, "貸 no está en la app: no se crea"
      assert_equal "Aparece en todas partes", entries["人"].why_now
    end

    test "completa en kanji_study solo lo que está vacío" do
      import

      hito = kanjis(:hito).reload
      assert_equal "persona", hito.meaning_es, "no pisa el significado"
      assert_equal @lesson, hito.lesson
      assert_equal "ジン、ニン", hito.on_readings_text
      assert_equal "ひと", hito.kun_readings_text

      taberu = kanjis(:taberu).reload
      assert_equal lessons(:l01), taberu.lesson, "no pisa la lección"
      assert_equal "comer", taberu.meaning_es
    end

    test "el vocabulario con lectura se enlaza con palabras de kanji_study" do
      result = import
      entries = section("vocabulary").entries.index_by(&:term)

      assert_equal "たべる", entries["食べる"].reading
      assert_equal "かす", entries["貸す"].reading, "deducida de la tabla de kanji: か(す)"
      assert_equal "そうりょうむりょう", entries["送料無料"].reading

      souvenir = entries["お土産"].word
      assert_equal [ "お土産", "おみやげ", "Recuerdo de un viaje", @lesson ],
                   [ souvenir.text, souvenir.reading, souvenir.meaning_es, souvenir.lesson ]
      assert_equal %w[verbs verbs verbs verbs], entries.values_at("食べる", "貸す", "です", "だ").map(&:group)
      assert result.words_created.positive?
    end

    test "lo que no tiene lectura queda sin palabra y como aviso" do
      result = import
      entries = section("vocabulary").entries.index_by(&:term)

      assert_nil entries["LINEする"].word
      assert_nil entries["料理"].reading
      assert_equal "(をする)", entries["料理"].note
      assert_includes result.warnings, "L08 料理: sin lectura (complétala en la app)"
    end

    test "importa el checklist con sus grupos y lo ya marcado" do
      import
      items = section("checklist").items

      assert_equal [ "Reconocimiento", "Reconocimiento", "Producción oral" ], items.map(&:group)
      assert_equal [ false, true, false ], items.map(&:checked?)
    end

    test "es idempotente y no pisa lo editado ni lo marcado" do
      import
      entry = section("vocabulary").entries.find_by!(term: "お土産")
      entry.update!(meaning_es: "omiyage, editado en la app")
      item = section("checklist").items.first
      item.check!(true)

      counts = -> { [ LessonSection, KanjiEntry, VocabularyEntry, ChecklistItem, MapPoint, KanjiStudy::Word ].map(&:count) }
      before = counts.call
      result = import

      assert_equal before, counts.call
      assert_equal 0, result.entries_created
      assert_equal 0, result.words_created
      assert_equal "omiyage, editado en la app", entry.reload.meaning_es
      assert item.reload.checked?
    end

    test "cada palabra del vocabulario tiene su tarjeta Leer, fuera de la cola de nuevas" do
      import
      words = section("vocabulary").entries.filter_map(&:word)

      assert words.any?
      words.each do |word|
        assert_equal [ [ "read", nil ] ], word.srs_cards.pluck(:card_type, :new_rank), word.text
      end
    end

    test "las tarjetas de vocabulario se crean una vez y se completan las que falten" do
      import
      missing = section("vocabulary").entries.find_by!(term: "お土産").word
      missing.srs_cards.delete_all # enlazada antes de que existieran estas tarjetas

      assert_difference -> { Srs::Card.count }, 1 do
        assert_equal 1, import.word_cards_created
      end
      assert_no_difference(-> { Srs::Card.count }) { import }
    end

    test "sin lecciones en la carpeta avisa" do
      assert_raises(ArgumentError) { Importer.call(source_dir: Rails.root.join("tmp/no-existe")) }
    end
  end
end
