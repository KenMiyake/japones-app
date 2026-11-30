# typed: false

module Minna
  # Marca o desmarca una casilla. Con Turbo reemplaza la casilla y el contador; sin JS,
  # vuelve a la lección.
  class ChecklistItemsController < ApplicationController
    def update
      @item = ChecklistItem.find(params[:id])
      @item.check!(params[:checked] == "1")
      @section = @item.checklist_section

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to lesson_path(@section.lesson, anchor: @section.key), status: :see_other }
      end
    end
  end
end
