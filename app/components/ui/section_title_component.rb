# typed: true

module Ui
  # Título de una sección dentro de una página (h2 pequeño):
  #   render Ui::SectionTitleComponent.new("Mnemotecnia", class: "mb-3")
  class SectionTitleComponent < ApplicationComponent
    def initialize(title, class: nil)
      @title = title
      @extra = binding.local_variable_get(:class)
    end

    def call
      tag.h2(@title, class: classes("text-xs font-medium uppercase tracking-[0.2em] text-nezumi", @extra))
    end
  end
end
