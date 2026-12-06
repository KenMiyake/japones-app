# typed: true

module KanjiStudy
  # Cambia el modo de práctica (tarjeta / papel / por confirmar) desde la tarjeta del grupo
  # (Distinguir) o desde la ficha de un kanji. Con `return_to` (solo rutas de la propia app)
  # vuelve a esa página; si no, actualiza la tarjeta y el resumen con Turbo Streams.
  class ConfusablePracticeModesController < ApplicationController
    def update
      @group = ConfusableGroup.includes(:kanjis).find(params[:confusable_group_id])
      mode = params[:practice_mode].presence_in(ConfusableGroup.practice_modes.keys)
      return reject_invalid_mode unless mode

      @group.update!(practice_mode: mode)

      if (return_to = url_from(params[:return_to]))
        redirect_to return_to, notice: "Familia #{@group.label}: #{helpers.practice_mode_label(@group.practice_mode)}.",
                               status: :see_other
        return
      end

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_back_or_to confusable_groups_path, status: :see_other }
      end
    rescue ActiveRecord::RecordInvalid
      reject_invalid_mode
    end

    private

    def reject_invalid_mode
      respond_to do |format|
        format.turbo_stream { head :unprocessable_content }
        format.html { redirect_back_or_to confusable_groups_path, alert: "Modo de práctica no válido.", status: :see_other }
      end
    end
  end
end
