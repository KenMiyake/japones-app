# typed: false

require "test_helper"

module Minna
  class MapPointsControllerTest < ActionDispatch::IntegrationTest
    setup do
      Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))
      @point = MapPoint.find_by!(point: "Pasado かったです")
    end

    test "cambia el estado y con Turbo reemplaza el punto y el recuento" do
      patch map_point_path(@point), params: { status: "yellow" }, as: :turbo_stream

      assert_response :success
      assert_equal "yellow", @point.reload.status
      assert_select "turbo-stream[action=replace][target=?]", "map_point_#{@point.id}"
      assert_select "turbo-stream[action=replace][target=?]", "counts_map_section_#{@point.map_section_id}"
    end

    test "sin JS vuelve a la pestaña Mapa de la lección" do
      patch map_point_path(@point), params: { status: "green" }

      assert_redirected_to lesson_path(lessons(:l08), anchor: "map")
      assert_equal "green", @point.reload.status
    end

    test "un estado desconocido deja el punto sin estado" do
      patch map_point_path(@point), params: { status: "azul" }, as: :turbo_stream

      assert_nil @point.reload.status
    end
  end
end
