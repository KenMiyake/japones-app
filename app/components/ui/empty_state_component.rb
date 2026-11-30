# typed: true

module Ui
  # Caja punteada para cuando no hay nada que mostrar. El texto va en el bloque:
  #   <%= render Ui::EmptyStateComponent.new do %>Todavía no hay grupos.<% end %>
  class EmptyStateComponent < ApplicationComponent
    def initialize(class: nil)
      @extra = binding.local_variable_get(:class)
    end

    def call
      tag.p(content, class: classes("rounded-md border border-dashed border-sumi/20 p-8 text-nezumi", @extra))
    end
  end
end
