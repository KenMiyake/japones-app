# typed: true

module KanjiStudy
  class KanjisController < ApplicationController
    before_action :set_kanji, only: %i[show edit update destroy]

    # Filtros que se combinan: semana (week), estado (status: known, pending, difficult) y
    # buscador (q). Sabidos, Pendientes y Difíciles tienen además su pantalla propia.
    STATUSES = %w[known pending difficult].freeze

    def index
      @plan_weeks = PlanWeek.ordered
      @filter = params[:week].presence
      @status = params[:status].presence_in(STATUSES)
      @query = params[:q].to_s.strip
      kanjis = with_status(filtered_kanjis)
      kanjis = kanjis.search(@query) if @query.present?
      @kanjis = kanjis.includes(:plan_week, :lesson, :readings).in_plan_order
    end

    def show
      siblings = @kanji.lesson_siblings
      @sibling_index = siblings.index { |kanji| kanji.id == @kanji.id }
      @siblings_count = siblings.size
      if @sibling_index
        @previous_kanji = siblings[@sibling_index - 1] if @sibling_index.positive?
        @next_kanji = siblings[@sibling_index + 1]
      end
    end

    def new
      @kanji = Kanji.new(plan_week: PlanWeek.find_by(code: params[:week]))
      @kanji.readings.build(kind: "on")
      @kanji.readings.build(kind: "kun")
    end

    def create
      @kanji = Kanji.new(kanji_params)

      if @kanji.save
        redirect_to kanji_path(@kanji), notice: saved_notice("creado")
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
      # Un kanji recién sembrado no tiene lecturas: se ofrecen filas vacías para empezar
      # (las filas vacías se ignoran al guardar).
      if @kanji.readings.empty?
        @kanji.readings.build(kind: "on")
        @kanji.readings.build(kind: "kun")
      end
    end

    def update
      if @kanji.update(kanji_params)
        redirect_to kanji_path(@kanji), notice: saved_notice("actualizado")
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @kanji.destroy!
      redirect_to kanjis_path, notice: "Kanji #{@kanji.character} eliminado.", status: :see_other
    end

    private

    def set_kanji
      @kanji = Kanji.includes(:readings, :plan_week, :lesson, :known_mark, :words, :components, :srs_cards, confusable_groups: :kanjis)
                    .find_by!(character: params[:id])
    end

    def filtered_kanjis
      case @filter
      when nil then Kanji.all
      when "none" then Kanji.without_plan_week
      else Kanji.in_plan_week(PlanWeek.find_by!(code: @filter))
      end
    end

    def with_status(kanjis)
      case @status
      when "known" then kanjis.known
      when "pending" then kanjis.incomplete
      when "difficult" then kanjis.where(id: DifficultKanjis.new.kanji_ids)
      else kanjis
      end
    end

    def saved_notice(verb)
      notice = "Kanji #{@kanji.character} #{verb}."
      created = @kanji.created_components.to_a.map(&:token)
      created.any? ? "#{notice} Piezas nuevas: #{created.join(" · ")}." : notice
    end

    def kanji_params
      params.expect(kanji: [
        :character, :plan_week_id, :position, :lesson_id, :meaning_es, :mnemonic, :notes,
        :keyword, :anchor_word, :anchor_reading, :example_sentence, :example_cloze, :example_translation,
        component_tokens: [],
        readings_attributes: [ [ :id, :kind, :kana, :okurigana, :taught, :_destroy ] ]
      ])
    end
  end
end
