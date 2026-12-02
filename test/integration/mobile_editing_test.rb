# typed: false

require "test_helper"

# La edición queda en el escritorio (ADR 0008): en el móvil los enlaces de crear, editar y
# borrar se ocultan con max-lg:hidden, pero siguen en la página y sus rutas funcionan.
class MobileEditingTest < ActionDispatch::IntegrationTest
  test "la ficha del kanji oculta en el móvil editar, eliminar y agregar palabras" do
    kanji = kanjis(:taberu)
    get kanji_path(kanji)

    assert_select "[class~='max-lg:hidden'] a[href=?]", edit_kanji_path(kanji)
    assert_select "[class~='max-lg:hidden'] form[action=?]", kanji_path(kanji)
    assert_select "a[class~='max-lg:hidden'][href^=?]", new_word_path
  end

  test "los listados ocultan en el móvil el botón de crear" do
    { kanjis_path => new_kanji_path, words_path => new_word_path,
      components_path => new_component_path, confusable_groups_path => new_confusable_group_path }.each do |list, new_path|
      get list
      assert_select "a[class~='max-lg:hidden'][href^=?]", new_path
    end
  end

  test "las rutas de edición siguen disponibles" do
    get edit_kanji_path(kanjis(:taberu))

    assert_response :success
  end
end
