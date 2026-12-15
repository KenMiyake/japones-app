# typed: false

require "test_helper"

module Minna
  class MapPointTest < ActiveSupport::TestCase
    setup do
      @section = MapSection.create!
    end

    test "el estado es verde, amarillo, rojo o ninguno" do
      %w[green yellow red].each do |status|
        assert MapPoint.new(map_section: @section, point: "N も #{status}", status:).valid?
      end
      assert MapPoint.new(map_section: @section, point: "Sin estado").valid?
      assert_not MapPoint.new(map_section: @section, point: "Otro", status: "blue").valid?
    end

    test "un punto no se repite en el mismo mapa" do
      MapPoint.create!(map_section: @section, point: "N の N")

      assert_not MapPoint.new(map_section: @section, point: "N の N").valid?
    end

    test "el mapa cuenta sus puntos por estado" do
      MapPoint.create!(map_section: @section, point: "A", status: "green")
      MapPoint.create!(map_section: @section, point: "B", status: "yellow")
      MapPoint.create!(map_section: @section, point: "C", status: "yellow")
      MapPoint.create!(map_section: @section, point: "D")

      assert_equal({ "green" => 1, "yellow" => 2, "red" => 0 }, @section.reload.status_counts)
    end
  end
end
