# typed: true

require "test_helper"

module Minna
  class GuideParserTest < ActiveSupport::TestCase
    setup do
      @lesson = GuideParser.parse_file(Rails.root.join("packs/minna/test/fixtures/files/guide/lecciones/L08.md"))
    end

    test "lee el número y el título" do
      assert_equal 8, @lesson.number
      assert_equal "Prueba de importación", @lesson.title
    end

    test "lee los kanji curados, reparte las filas con varios kanji y salta las listas" do
      assert_equal %w[人 食 貸 借], @lesson.kanji.map(&:character)

      kasu = @lesson.kanji[2]
      assert_equal "prestar", kasu.meaning_es
      assert_equal "タイ", kasu.on_text
      assert_equal "か(す)", kasu.kun_text
      assert_equal "貸す、借金[しゃっきん]", kasu.compounds, "los compuestos se comparten"
      assert_equal "tomar prestado", @lesson.kanji[3].meaning_es
    end

    test "lee solo la tabla principal de verbos y separa las variantes" do
      assert_equal [ "食[た]べる", "貸す", "です", "だ" ], @lesson.verbs.map(&:raw)
      assert_equal "comer", @lesson.verbs.first.meaning_es
      assert_equal "Ichidan · Altísima", @lesson.verbs.first.note
    end

    test "lee el vocabulario de alta frecuencia en tabla, con el uso como significado" do
      terms = @lesson.high_frequency
      assert_equal [ "お土産[みやげ]", "送料[そうりょう]", "送料無料[むりょう]", "LINEする", "料理 (をする)" ], terms.map(&:raw)
      assert_equal [ "Gastos de envío", "envío gratis" ], terms[1, 2].map(&:meaning_es)
    end

    test "lee el vocabulario de alta frecuencia en una lista en línea" do
      lesson = GuideParser.new(<<~MD).parse
        # Lección 2 — これ・それ・あれ

        ## 6. Vocabulario

        **Alta frecuencia que falta** 🔧: スマホ (móvil), パソコン / PC, 充電器[じゅうでんき] (cargador, enchufe).

        **Falsos amigos.** マンション = piso.
      MD

      assert_equal [ "スマホ", "パソコン", "PC", "充電器[じゅうでんき]" ], lesson.high_frequency.map(&:raw)
      assert_equal "cargador, enchufe", lesson.high_frequency.last.meaning_es
    end

    test "lee el checklist con sus grupos y las casillas ya marcadas" do
      rows = @lesson.checklist
      assert_equal [ "Reconocimiento", "Reconocimiento", "Producción oral" ], rows.map(&:group)
      assert_equal [ false, true, false ], rows.map(&:checked)
      assert_equal "Leo 人 sin furigana.", rows.first.text
    end

    test "lee la gramática de la §2 como Markdown, sin su encabezado" do
      lesson = GuideParser.new(<<~MD).parse
        # Lección 9 — Gramática

        ## 2. Gramática

        ### は y が

        1. わたしは学生です。 — Soy estudiante.

        ## 3. Otra sección
      MD

      assert_equal "### は y が\n\n1. わたしは学生です。 — Soy estudiante.", lesson.grammar
    end

    test "sin §2 la gramática es nil" do
      assert_nil GuideParser.new("# Lección 9 — Sin gramática\n\n## 4. Kanji curados\n").parse.grammar
    end

    test "sin el título de la lección avisa" do
      assert_raises(ArgumentError) { GuideParser.new("## 4. Kanji curados").parse }
    end

    test "lee el mapa de la §1: qué cubre, objetivos y el estado de cada punto" do
      lesson = GuideParser.new(<<~MD).parse
        # Lección 9 — Mapa

        ## 1. Mapa de la lección

        **Qué cubre.** Oraciones nominales y el tema con は.

        **Al terminar deberías poder:**

        - Presentarte en 4 registros.
        - Usar も sin confundirlo con と.

        **Mapeo JLPT**

        | Punto | Nivel | Estado para ti |
        | --- | --- | --- |
        | N は N です | N5 | 🟢 |
        | N も | N5 | 🟡 (se cuela tras は: はも ✗) |
        | Vますたいです | N5 | 🟢 por oído, 🟡 en cortesía (〜たいですか al jefe) |
        | でした 🔧 | N5 | 🔴 |
        | Sin estado | N4 | por ver |

        **Qué ya usas por oído.** Texto que no se importa.

        ## 2. Puntos gramaticales
      MD

      map = lesson.map
      assert_equal "Oraciones nominales y el tema con は.", map.summary
      assert_equal [ "Presentarte en 4 registros.", "Usar も sin confundirlo con と." ], map.goals
      assert_equal [ "green", "yellow", "green", "red", nil ], map.points.map(&:status)
      assert_equal [ "N は N です", "N5" ], [ map.points.first.point, map.points.first.level ]
      assert_nil map.points.first.note
      assert_equal "se cuela tras は: はも ✗", map.points[1].note
      assert_equal "por oído, 🟡 en cortesía (〜たいですか al jefe)", map.points[2].note
      assert_equal "por ver", map.points.last.note
    end

    test "sin §1 el mapa es nil" do
      assert_nil GuideParser.new("# Lección 9 — Sin mapa\n\n## 2. Gramática\n\nAlgo.\n").parse.map
    end
  end
end
