# typed: false

require "test_helper"

module KanjiStudy
  class GuideImporterTest < ActiveSupport::TestCase
    FILES = Rails.root.join("packs/kanji_study/test/fixtures/files")
    GUIDE = FILES.join("guide")
    NO_EXTRAS = FILES.join("confusable_groups_extra_empty.csv")
    EXTRAS = FILES.join("confusable_groups_extra.csv")

    def import(extra_groups_csv: NO_EXTRAS)
      GuideImporter.call(source_dir: GUIDE, extra_groups_csv:)
    end

    def group(label)
      ConfusableGroup.includes(:kanjis).find { |g| g.label == label }
    end

    test "completa clave, palabra ancla, frase, lecturas y lección donde están vacías" do
      import
      hito = kanjis(:hito).reload

      assert_equal "ser humano", hito.keyword
      assert_equal "persona", hito.meaning_es, "no pisa el significado"
      assert_equal [ "日本人", "にほんじん" ], [ hito.anchor_word, hito.anchor_reading ]
      assert_equal "私は日本＿じゃありません。", hito.example_cloze
      assert_equal "No soy japonés.", hito.example_translation
      assert_equal "ジン、ニン", hito.on_readings_text
      assert_equal "ひと", hito.kun_readings_text
      assert_equal lessons(:l08), hito.lesson
    end

    test "toma el significado de la clave si falta, y salta las lecturas que no son limpias" do
      import
      aida = kanjis(:aida).reload

      assert_equal "intervalo", aida.meaning_es
      assert_equal "カン", aida.on_readings_text
      assert_equal "あいだ", aida.kun_readings_text
      assert_nil aida.example_sentence
    end

    test "no pisa lo escrito: mnemotecnia, notas, lección, lecturas ni bloques empezados" do
      kanjis(:taberu).update!(notes: "Mis notas")
      kanjis(:hito).update!(anchor_word: "人間")

      import
      taberu = kanjis(:taberu).reload
      hito = kanjis(:hito).reload

      assert_equal "Un techo sobre algo bueno para comer.", taberu.mnemonic
      assert_equal "Mis notas", taberu.notes
      assert_equal lessons(:l01), taberu.lesson
      assert_equal "た.べる", taberu.kun_readings_text
      assert_equal "comer (clave)", taberu.keyword
      assert_equal "人間", hito.anchor_word
      assert_nil hito.anchor_reading, "la lectura de la guía no se mezcla con una palabra ancla propia"
      assert_equal "私は日本人じゃありません。", hito.example_sentence
    end

    test "la historia de la guía llena la mnemotecnia vacía" do
      kanjis(:taberu).update!(mnemonic: nil)
      import

      assert_equal "Una historia de la guía", kanjis(:taberu).reload.mnemonic
    end

    test "crea como kanji de referencia, con su ficha y sin tarjetas, los que no están en la app" do
      result = import
      hon = Kanji.find_by!(character: "本")

      assert_equal [ "本" ], result.kanji_created
      assert_nil hon.plan_week
      assert_empty hon.srs_cards
      assert_equal "origen, libro", hon.keyword
      assert_equal [ "日本", "にほん" ], [ hon.anchor_word, hon.anchor_reading ]
      assert_equal "ホン", hon.on_readings_text
      assert_equal lessons(:l01), hon.lesson
      assert_empty import.kanji_created, "la segunda vez ya existe"
    end

    test "crea las familias nuevas sin duplicar las que ya existen" do
      result = import

      assert_equal %w[食/飯 貸/借 休/体], result.groups_created
      assert_equal [ "間/人/聞" ], result.groups_covered, "comparte 間 y 人 con el grupo 間/人"
      assert_equal %w[飯 貸 借 休 体], result.reference_kanji
      assert_equal 1, ConfusableGroup.includes(:kanjis).count { |g| g.kanjis.map(&:character).sort == %w[人 食].sort }
      assert_nil group("間/人/聞")
    end

    test "una familia nueva queda por confirmar, en la semana en que se conocen sus kanji" do
      import

      assert group("食/飯").practice_pending?
      assert group("食/飯").from_guide?, "recuerda que viene de la guía"
      assert_equal plan_weeks(:s1), group("食/飯").plan_week
      assert_nil group("休/体").plan_week
    end

    test "los kanji de referencia que crea se completan en la misma importación" do
      import

      assert_equal "prestar", Kanji.find_by!(character: "貸").keyword
    end

    test "pasa a tarjeta el grupo por confirmar cuya tarjeta Distinguir ya trae la guía, con su tarjeta" do
      result = import
      aida_hito = confusable_groups(:aida_hito).reload

      assert_includes result.groups_to_card, "間/人"
      assert aida_hito.practice_card?
      assert Srs::Card.exists?(reviewable: aida_hito, card_type: "distinguish")
    end

    test "un grupo en papel sigue en papel aunque la guía traiga su tarjeta" do
      kasu = ConfusableGroup.create!(characters: "貸/借", plan_week: plan_weeks(:s1), practice_mode: :paper)

      first = import
      second = import

      assert kasu.reload.practice_paper?
      assert_not_includes first.groups_to_card + second.groups_to_card, "貸/借"
      assert_not_includes first.groups_created, "貸/借"
      assert_not Srs::Card.exists?(reviewable: kasu)
    end

    test "las filas mal formadas de kanji.txt se avisan" do
      Dir.mktmpdir do |dir|
        FileUtils.cp_r(GUIDE.join("kanji"), dir)
        File.open(File.join(dir, "kanji/anki/kanji.txt"), "a") { |file| file.write("人々\tgente\n") }

        warnings = GuideImporter.call(source_dir: dir, extra_groups_csv: NO_EXTRAS).warnings

        assert_equal 1, warnings.size
        assert_match "«人々» no es un solo kanji", warnings.first
      end
    end

    test "es idempotente" do
      import(extra_groups_csv: EXTRAS)
      snapshot = Kanji.order(:id).map(&:attributes)
      groups = ConfusableGroup.order(:id).map(&:attributes)

      again = import(extra_groups_csv: EXTRAS)

      assert_equal 0, again.kanji_completed
      assert_empty again.kanji_created
      assert_empty again.groups_created
      assert_empty again.groups_to_card
      assert_equal snapshot, Kanji.order(:id).map(&:attributes)
      assert_equal groups, ConfusableGroup.order(:id).map(&:attributes)
    end

    test "los grupos extra del repo se crean con su semana y su modo, antes que las familias de la guía" do
      result = import(extra_groups_csv: EXTRAS)

      assert_equal %w[間/聞 飯/魚], result.groups_created.first(2)
      assert group("間/聞").practice_card?
      assert_equal plan_weeks(:s5), group("間/聞").plan_week
      assert Srs::Card.exists?(reviewable: group("間/聞"), card_type: "distinguish")
      assert_includes result.groups_covered, "間/人/聞"
    end

    test "un grupo extra que ya existe no se duplica ni cambia de modo" do
      result = import(extra_groups_csv: EXTRAS)

      assert confusable_groups(:hito_taberu).reload.practice_card?, "el CSV dice papel, pero manda la app"
      assert_equal 1, ConfusableGroup.includes(:kanjis).count { |g| g.kanjis.map(&:character).sort == %w[人 食].sort }
      assert_not_includes result.groups_created, "人/食"
    end

    test "un grupo extra no se crea si otro grupo ya contiene todos sus kanji (ampliado en la app)" do
      wider = ConfusableGroup.create!(characters: "間/聞/食", plan_week: plan_weeks(:s5), practice_mode: :paper)

      2.times { import(extra_groups_csv: EXTRAS) }

      assert_nil group("間/聞")
      assert wider.reload.practice_paper?
    end

    test "un par extra se carga antes que la familia del §5 que lo contiene, que queda cubierta" do
      result = import(extra_groups_csv: EXTRAS)

      assert group("間/聞"), "como 日/目 frente a 日/目/白 en una base nueva"
      assert_includes result.groups_covered, "間/人/聞"
      assert_nil group("間/人/聞")
    end

    test "si la semana de un grupo extra no existe, avisa y usa la de sus kanji" do
      result = import(extra_groups_csv: EXTRAS)

      assert_includes result.warnings, "飯/魚: la semana S9 no existe; queda sin semana y, por tanto, sin tarjeta"
      assert group("飯/魚").practice_pending?
    end

    test "el archivo de grupos extra del repo es válido" do
      rows = CSV.read(GuideImporter::EXTRA_GROUPS_CSV, headers: true, encoding: "UTF-8")

      assert rows.all? { |row| row["semana"].match?(/\AS\d\z/) }
      assert rows.all? { |row| row["par"].scan(/\p{Han}/).uniq.size >= 2 }
      assert rows.all? { |row| GuideImporter::PRACTICE_MODES.key?(row["tarjeta"]) }
    end

    test "falla si falta un archivo de la guía" do
      error = assert_raises(ArgumentError) { GuideImporter.call(source_dir: Rails.root.join("tmp/no-existe")) }
      assert_match "kanji.txt", error.message
    end
  end
end
