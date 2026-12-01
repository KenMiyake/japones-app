# typed: true

module Srs
  # Las dos caras de una tarjeta. Es la base de los componentes que registra cada dominio
  # (Srs::CardFaces): reciben la tarjeta y la cara (:front o :back) y definen `type_label`.
  # Este, el genérico, muestra el repasable como texto.
  class CardFacesComponent < ApplicationComponent
    SIDES = %i[front back].freeze

    def initialize(card:, side:)
      raise ArgumentError, "cara desconocida: #{side.inspect}" unless SIDES.include?(side)

      @card = card
      @side = side
    end

    # Nombre del tipo de tarjeta para mostrar ("Leer").
    def self.type_label(card)
      card.card_type.humanize
    end

    # Nombre corto de lo que se repasa ("場"), para listas como "Último: 場 · Leer".
    def self.short_label(card)
      card.reviewable.to_s
    end

    def call
      front? ? tag.p(@card.reviewable.to_s, class: "text-3xl") : tag.p(@card.card_type, class: "text-nezumi")
    end

    private

    def front?
      @side == :front
    end

    def reviewable
      @card.reviewable
    end
  end
end
