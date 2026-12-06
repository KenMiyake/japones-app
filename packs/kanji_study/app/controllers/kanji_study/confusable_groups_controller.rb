# typed: true

module KanjiStudy
  class ConfusableGroupsController < ApplicationController
    before_action :set_group, only: %i[edit update destroy]

    # ?practice=pending muestra solo los grupos por confirmar (o card / paper). Sin filtro,
    # los por confirmar van primero en su propio bloque y el resto, por semana.
    def index
      groups = ConfusableGroup.includes(:plan_week, :kanjis).in_plan_order.to_a
      filter = helpers.practice_filter
      if filter
        groups = groups.select { |group| group.practice_mode == filter }
        @pending_groups = []
      else
        @pending_groups, groups = groups.partition(&:practice_pending?)
      end
      @groups_by_week = groups.group_by(&:plan_week)
    end

    def new
      @group = ConfusableGroup.new(plan_week: PlanWeek.find_by(code: params[:week]))
    end

    def create
      @group = ConfusableGroup.new(group_params)

      if @group.save
        redirect_to confusable_groups_path, notice: saved_notice("creada")
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
    end

    def update
      if @group.update(group_params)
        redirect_to confusable_groups_path, notice: saved_notice("actualizada")
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      label = @group.label
      @group.destroy!
      redirect_to confusable_groups_path, notice: "Familia #{label} eliminada.", status: :see_other
    end

    private

    def set_group
      @group = ConfusableGroup.includes(:kanjis).find(params[:id])
    end

    def group_params
      params.expect(confusable_group: %i[characters plan_week_id practice_mode hint])
    end

    def saved_notice(verb)
      notice = "Familia #{@group.label} #{verb}."
      created = @group.created_kanjis.to_a.map(&:character)
      created.any? ? "#{notice} Kanji de referencia creados: #{created.join(' ')}." : notice
    end
  end
end
