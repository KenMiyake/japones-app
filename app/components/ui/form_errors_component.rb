# typed: true

module Ui
  # Resumen de errores de validación de un registro. No muestra nada si no hay errores.
  #   render Ui::FormErrorsComponent.new(record: @kanji)
  class FormErrorsComponent < ApplicationComponent
    def initialize(record:)
      @messages = record.errors.full_messages.uniq
    end

    def render?
      @messages.any?
    end
  end
end
