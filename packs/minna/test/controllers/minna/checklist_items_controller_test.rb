# typed: false

require "test_helper"

module Minna
  class ChecklistItemsControllerTest < ActionDispatch::IntegrationTest
    setup do
      Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))
      @item = ChecklistItem.find_by!(text: "Leo 人 sin furigana.")
    end

    test "marca la casilla y con Turbo reemplaza la casilla y el contador" do
      patch checklist_item_path(@item), params: { checked: "1" }, as: :turbo_stream

      assert_response :success
      assert @item.reload.checked?
      assert_select "turbo-stream[action=replace][target=?]", "checklist_item_#{@item.id}"
      assert_match "2 de 3", response.body
    end

    test "desmarca la casilla y sin JS vuelve a la lección" do
      @item.check!(true)

      patch checklist_item_path(@item), params: { checked: "0" }

      assert_redirected_to lesson_path(lessons(:l08), anchor: "checklist")
      assert_not @item.reload.checked?
    end
  end
end
