# typed: false

module Minna
  # Cambia el estado de un punto del mapa de la lección (🟢 / 🟡 / 🔴). Con Turbo reemplaza el
  # punto y el recuento; sin JS, vuelve a la pestaña Mapa de la lección.
  class MapPointsController < ApplicationController
    def update
      @point = MapPoint.find(params[:id])
      @point.update!(status: params[:status].presence_in(MapPoint::STATUSES))
      @section = @point.map_section

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to lesson_path(@section.lesson, anchor: @section.key), status: :see_other }
      end
    end
  end
end
