# typed: false

require "test_helper"

# Modo edición (D4): toda acción de crear, editar o borrar de kanji_study lleva data-edit-only,
# para que el interruptor «Editar» de la barra superior la oculte mientras no esté activo.
# Marcar sabido, «Olvidado» y el modo de práctica no son edición.
class KanjiStudyEditOnlyTest < ActionDispatch::IntegrationTest
  EDIT_ACTIONS = "main a[href$='/new'], main a[href*='/new?'], main a[href*='/edit'], " \
                 "main form:has(input[name=_method][value=delete]) button"

  test "las acciones de crear, editar y borrar de las pantallas principales llevan data-edit-only" do
    Srs::Card.for(kanjis(:taberu), :read).update!(state: "review", lapses: 2) # aparece en Difíciles
    pages = [ kanjis_path, kanji_path(kanjis(:taberu)), words_path, components_path, confusable_groups_path,
              plan_week_path(plan_weeks(:s1)), plan_week_path(plan_weeks(:s5)), difficult_kanjis_path,
              pending_kanjis_path(week: "all"), kanjis_path(status: "pending") ]

    pages.each do |path|
      get path
      actions = css_select(EDIT_ACTIONS)
      assert actions.any?, "#{path}: no se encontró ninguna acción de edición"
      actions.each do |element|
        assert element.key?("data-edit-only"), "#{path}: falta data-edit-only en #{element.to_html.squish.truncate(160)}"
      end
    end
  end

  test "marcar sabido, «Olvidado» y el modo de práctica no son edición" do
    Srs::Card.for(kanjis(:taberu), :read).update!(state: "review", due_at: 1.day.from_now)
    get kanji_path(kanjis(:taberu))
    assert_select "form[action*='/forgot'] button:not([data-edit-only])", "Olvidado"

    get confusable_groups_path
    assert_select "form[action*='/practice_mode'] button[data-edit-only]", count: 0

    get known_kanjis_path
    assert_select "main [data-edit-only]", count: 0
  end
end
