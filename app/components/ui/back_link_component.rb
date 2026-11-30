# typed: true

module Ui
  # Enlace "← volver" para el móvil; en escritorio cumple esa función la ruta de la barra superior.
  #   render Ui::BackLinkComponent.new("Lecciones", lessons_path)
  class BackLinkComponent < ApplicationComponent
    def initialize(label, path)
      @label = label
      @path = path
    end

    def call
      tag.nav(class: "mb-8 text-sm lg:hidden print:hidden") do
        link_to(@path, class: "inline-flex items-center gap-2 text-nezumi transition-colors hover:text-sumi") do
          safe_join([ tag.span("←", "aria-hidden": "true"), " ", @label ])
        end
      end
    end
  end
end
