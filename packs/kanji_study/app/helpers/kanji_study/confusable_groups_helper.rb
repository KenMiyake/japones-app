# typed: false

module KanjiStudy
  module ConfusableGroupsHelper
    # 朱 queda para «hoy», la navegación activa y el kanji resaltado: «tarjeta» va en neutro.
    PRACTICE_MODE_TONES = { card: :neutral, paper: :neutral, pending: :warning }.freeze

    def practice_mode_label(mode)
      t("kanji_study.practice_modes.#{mode}")
    end

    def practice_mode_badge(group)
      badge practice_mode_label(group.practice_mode), tone: PRACTICE_MODE_TONES.fetch(group.practice_mode.to_sym)
    end

    def practice_mode_options
      ConfusableGroup.practice_modes.keys.map { |mode| [ practice_mode_label(mode), mode ] }
    end

    # Filtro del listado de Distinguir (?practice=pending). Viaja también en los botones del
    # control segmentado, para que el resumen siga marcado tras cambiar un modo.
    def practice_filter
      params[:practice].presence_in(ConfusableGroup.practice_modes.keys)
    end

    # Primero lo que falta decidir.
    def practice_modes_pending_first
      ConfusableGroup.practice_modes.keys.sort_by { |mode| mode == "pending" ? 0 : 1 }
    end

    # { "card" => 6, "paper" => 2, "pending" => 14 }
    def practice_mode_counts
      ConfusableGroup.group(:practice_mode).count
    end
  end
end
