# typed: false

require "test_helper"

module KanjiStudy
  class KanjisControllerTest < ActionDispatch::IntegrationTest
    test "el listado agrupa por semana y deja al final los sin semana" do
      get kanjis_path

      assert_response :success
      assert_select "turbo-frame#kanji_list" do
        assert_select "section", 3
        assert_select "section:first-of-type h2", /S1/
        assert_select "section:last-of-type h2", /Sin semana/
        assert_select "a##{dom_id(kanjis(:taberu))}", /食/
      end
    end

    test "filtra por semana y por kanji sin semana" do
      get kanjis_path(week: "S5")
      assert_select "a##{dom_id(kanjis(:aida))}"
      assert_select "a##{dom_id(kanjis(:taberu))}", count: 0
      assert_select "select[name=week] option[selected]", /S5/

      get kanjis_path(week: "none")
      assert_select "a##{dom_id(kanjis(:hito))}"
      assert_select "a##{dom_id(kanjis(:aida))}", count: 0
    end

    test "el buscador encuentra por carácter, significado, clave y lectura (también on escrita en hiragana)" do
      kanjis(:hito).update!(keyword: "gente")
      { "食事" => :taberu, "PERSONA" => :hito, "gent" => :hito, "しょく" => :taberu, "たべる" => :taberu }.each do |q, expected|
        get kanjis_path(q:)

        assert_select "a##{dom_id(kanjis(expected))}", { count: 1 }, "«#{q}» debería encontrar #{expected}"
        assert_select "a##{dom_id(kanjis(:aida))}", { count: 0 }, "«#{q}» no debería encontrar 間"
      end
      assert_select "input#kanji_search[name=q][data-turbo-permanent][value=たべる]"
    end

    test "sin resultados en la búsqueda lo dice" do
      get kanjis_path(q: "zzz")

      assert_select "turbo-frame#kanji_list", /No hay kanji que coincidan con «zzz»/
    end

    test "filtra por estado: sabidos, pendientes y difíciles, combinable con la semana y la búsqueda" do
      # 人 ya está sabido (fixture)
      Srs::Card.for(kanjis(:aida), :read).update!(state: "review", lapses: 2)

      get kanjis_path(status: "known")
      assert_select "a##{dom_id(kanjis(:hito))}"
      assert_select "a##{dom_id(kanjis(:taberu))}", count: 0
      assert_select "nav[aria-label='Filtrar por estado'] a[aria-current=page][class~='ring-1']", "Sabidos"
      assert_select "#kanji_status_note a[href=?]", known_kanjis_path

      get kanjis_path(status: "pending")
      assert_select "a##{dom_id(kanjis(:aida))}"
      assert_select "a##{dom_id(kanjis(:taberu))}", count: 0 # completo
      assert_select "#kanji_status_note a[data-edit-only][href=?]", pending_kanjis_path(week: "all")

      get kanjis_path(status: "difficult")
      assert_select "a##{dom_id(kanjis(:aida))}"
      assert_select "a##{dom_id(kanjis(:hito))}", count: 0

      get kanjis_path(status: "pending", week: "none", q: "persona")
      assert_select "a##{dom_id(kanjis(:hito))}"
      assert_select "select[name=week] option[selected][value=none]"
      assert_select "nav[aria-label='Filtrar por estado'] a[href=?]", kanjis_path(week: "none", status: "known", q: "persona")
      assert_select "form input[type=hidden][name=status][value=pending]"
    end

    test "Difíciles vacío ofrece ir al repaso" do
      get kanjis_path(status: "difficult")

      assert_select "turbo-frame#kanji_list a[href=?]", review_path, "Ir al repaso"
    end

    test "las rutas de Sabidos, Pendientes y Difíciles siguen funcionando" do
      [ known_kanjis_path, pending_kanjis_path, difficult_kanjis_path ].each do |path|
        get path
        assert_response :success
        assert_select "nav[aria-label] a[href=?]", kanjis_path # miga de pan hacia la lista
      end
    end

    test "el punto ocre solo avisa la excepción: tiene significado pero le faltan lecturas o lección" do
      get kanjis_path

      assert_select "a##{dom_id(kanjis(:hito))} [data-tile-warning][title=?]", "sin lecturas · sin lección"
      assert_select "a##{dom_id(kanjis(:taberu))} [data-tile-warning]", count: 0 # completo
      assert_select "a##{dom_id(kanjis(:aida))} [data-tile-warning]", count: 0 # sin significado: ya se ve «—»
      assert_select "a##{dom_id(kanjis(:hito))} span.line-clamp-2", "persona"
      assert_select "p", /Punto ocre: el kanji tiene significado, pero le faltan lecturas o lección/
    end

    test "una semana inexistente en el filtro responde 404" do
      get kanjis_path(week: "S99")

      assert_response :not_found
    end

    test "la ficha pasa al kanji anterior y al siguiente de la misma lección, en el orden del plan" do
      kanjis(:taberu).update!(position: 2)
      first = Kanji.create!(character: "飲", plan_week: plan_weeks(:s1), position: 1, lesson: lessons(:l01))
      reference = Kanji.create!(character: "茶", lesson: lessons(:l01)) # sin semana: al final

      get kanji_path(kanjis(:taberu))

      assert_select "nav[data-controller=pager]" do
        assert_select "a[rel=prev][data-pager-target=previous][href=?]", kanji_path(first), /飲/
        assert_select "a[rel=next][data-pager-target=next][href=?]", kanji_path(reference), /茶/
        assert_select "span", "L01 · kanji 2 de 3"
      end

      get kanji_path(first)
      assert_select "nav[data-controller=pager] a[rel=prev]", count: 0
      assert_select "nav[data-controller=pager] a[rel=next][href=?]", kanji_path(kanjis(:taberu))
    end

    test "sin lección pasa por la semana; sin compañeros no hay navegación" do
      Kanji.create!(character: "飲", plan_week: plan_weeks(:s5), position: 2)

      get kanji_path("飲")
      assert_select "nav[data-controller=pager] a[rel=prev][href=?]", kanji_path("間") # 間 tiene L08: no comparte lección
      get kanji_path(kanjis(:hito))
      assert_select "nav[data-controller=pager]", count: 0
    end

    test "la ficha no ofrece eliminar; la pantalla de edición sí, con confirmación" do
      get kanji_path(kanjis(:taberu))
      assert_select "form[action=?] input[name=_method][value=delete]", kanji_path(kanjis(:taberu)), count: 0
      assert_select "a[data-edit-only][href=?]", edit_kanji_path(kanjis(:taberu)), "Editar"

      get edit_kanji_path(kanjis(:taberu))
      assert_select "form[action=?] button[data-turbo-confirm]", kanji_path(kanjis(:taberu)), "Eliminar kanji"
    end

    test "la clave solo aparece si dice algo distinto del significado" do
      kanjis(:taberu).update!(keyword: "Comer")
      get kanji_path(kanjis(:taberu))
      assert_select "dt", text: "Clave", count: 0

      kanjis(:taberu).update!(keyword: "alimento")
      get kanji_path(kanjis(:taberu))
      assert_select "dt", "Clave"
      assert_select "dd", "alimento"
    end

    test "un grupo por confirmar se decide desde la ficha y vuelve a ella" do
      group = confusable_groups(:aida_hito)
      get kanji_path("間")

      assert_select "##{dom_id(group, :kanji)}", /por confirmar/ do
        assert_select "form[action=?] button", confusable_group_practice_mode_path(group), 2
        assert_select "input[name=return_to][value=?]", kanji_path("間")
      end
      assert_select "##{dom_id(confusable_groups(:hito_taberu), :kanji)}", count: 0 # 間 no está en ese grupo

      patch confusable_group_practice_mode_path(group), params: { practice_mode: "card", return_to: kanji_path("間") },
                                                        as: :turbo_stream
      assert_redirected_to kanji_path("間")
      assert group.reload.practice_card?
      follow_redirect!
      assert_select "##{dom_id(group, :kanji)} form", count: 0
    end

    test "la ficha se encuentra por el carácter y muestra lecturas y avisos" do
      get kanji_path("間")
      assert_response :success
      assert_select "h1", /Sin significado/
      assert_select "dd", /fuera del rango de S5/

      get kanji_path(kanjis(:taberu))
      assert_select "h1", "comer"
      assert_select "dd span[title='La enseña Minna']", /ショク/
      assert_select "dd", /た·べる/
    end

    test "la ficha muestra la clave, la palabra ancla y la frase de ejemplo; se editan en el formulario" do
      kanji = kanjis(:taberu)
      patch kanji_path(kanji), params: { kanji: {
        keyword: "comer", anchor_word: "食事", anchor_reading: "しょくじ",
        example_sentence: "食堂で食べます。", example_cloze: "＿堂で食べます。", example_translation: "Como en el comedor."
      } }
      assert_redirected_to kanji_path(kanji)

      get kanji_path(kanji)
      assert_select "dd", /食事\s+しょくじ/
      assert_select "#example_sentence", /食堂で食べます。\s+Como en el comedor\./

      get edit_kanji_path(kanji)
      assert_select "input[name='kanji[example_cloze]'][value='＿堂で食べます。']"
    end

    test "el formulario nuevo trae una fila on y una kun, y la semana pedida" do
      get new_kanji_path(week: "S5")

      assert_response :success
      assert_select "select[name='kanji[plan_week_id]'] option[selected][value=?]", plan_weeks(:s5).id.to_s
      assert_select "[data-nested-form-target=list] [data-nested-form-row]", 2
      assert_select "template[data-nested-form-target=template]"
      # Ojo con YAML: un valor On sin comillas se lee como true.
      assert_select "[data-nested-form-row] select option[value=on]", "On"
      assert_select "[data-nested-form-row] select option[value=kun]", "Kun"
    end

    test "al editar un kanji sin lecturas ofrece una fila on y una kun; con lecturas, solo las suyas" do
      get edit_kanji_path(kanjis(:hito))
      assert_select "[data-nested-form-target=list] [data-nested-form-row]", 2

      get edit_kanji_path(kanjis(:taberu))
      assert_select "[data-nested-form-target=list] [data-nested-form-row][data-new-record=false]", 2
      assert_select "[data-nested-form-target=list] [data-nested-form-row][data-new-record=true]", 0
    end

    test "crea un kanji con sus lecturas" do
      assert_difference -> { Kanji.count } => 1, -> { KanjiReading.count } => 2 do
        post kanjis_path, params: { kanji: {
          character: "水", meaning_es: "agua", plan_week_id: plan_weeks(:s1).id,
          readings_attributes: {
            "0" => { kind: "on", kana: "スイ", taught: "1" },
            "1" => { kind: "kun", kana: "みず", taught: "0" },
            "1700000000000" => { kind: "kun", kana: "", okurigana: "" }
          }
        } }
      end

      kanji = Kanji.find_by!(character: "水")
      assert_redirected_to kanji_path(kanji)
      assert_equal %w[スイ みず], kanji.readings.map(&:kana)
      assert kanji.readings.first.taught?
      follow_redirect!
      assert_select "[role=status]", /Kanji 水 creado/
    end

    test "con datos inválidos vuelve a mostrar el formulario con los errores" do
      assert_no_difference -> { Kanji.count } do
        post kanjis_path, params: { kanji: {
          character: "あ",
          readings_attributes: { "0" => { kind: "on", kana: "すい" } }
        } }
      end

      assert_response :unprocessable_content
      assert_select "[role=alert]", /debe ser un solo kanji/
      assert_select "[data-nested-form-row] p", /katakana/
    end

    test "actualiza datos, agrega y elimina lecturas" do
      kanji = kanjis(:taberu)

      patch kanji_path(kanji), params: { kanji: {
        meaning_es: "comer; comida",
        readings_attributes: {
          "0" => { id: kanji_readings(:taberu_shoku).id, kind: "on", kana: "ショク" },
          "1" => { id: kanji_readings(:taberu_ta).id, _destroy: "1" },
          "1700000000000" => { kind: "kun", kana: "く", okurigana: "う" }
        }
      } }

      assert_redirected_to kanji_path(kanji)
      kanji.reload
      assert_equal "comer; comida", kanji.meaning_es
      assert_equal %w[ショク く], kanji.readings.map(&:kana)
    end

    test "si se cambia el carácter, redirige a la nueva URL" do
      patch kanji_path(kanjis(:hito)), params: { kanji: { character: "入" } }

      assert_redirected_to kanji_path("入")
    end

    test "elimina el kanji" do
      assert_difference -> { Kanji.count }, -1 do
        delete kanji_path(kanjis(:taberu))
      end

      assert_redirected_to kanjis_path
      assert_response :see_other
    end

    test "la página de la semana muestra sus kanji (sección registrada por el pack)" do
      get plan_week_path(plan_weeks(:s1))

      assert_select "section#kanji_section" do
        assert_select "a##{dom_id(kanjis(:taberu))}", /食/
        assert_select "a[href=?]", new_kanji_path(week: "S1")
      end
      assert_select "section#kanji_section", /1 · 1 completos/
    end

    test "el sidebar marca Kanji como sección activa" do
      get kanji_path(kanjis(:taberu))

      assert_select "aside#sidebar nav a[aria-current=page]", /Kanji/
    end
  end
end
