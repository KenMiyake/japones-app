# typed: true

module Srs
  # Cómo se ve cada tarjeta. srs no conoce los dominios: cada pack registra el componente
  # que dibuja las caras de lo que repasa (ver Srs::CardFacesComponent).
  #
  #   # packs/<pack>/config/initializers/srs_card_faces.rb
  #   Rails.application.config.to_prepare do
  #     Srs::CardFaces.register("KanjiStudy::Kanji", "KanjiStudy::KanjiCardFacesComponent")
  #   end
  #
  # Se guardan nombres (no clases) para que la recarga de código en desarrollo no deje
  # clases viejas. Lo que no está registrado se dibuja con Srs::CardFacesComponent.
  module CardFaces
    @components = {}

    class << self
      def register(reviewable_type, component_name)
        @components[reviewable_type.to_s] = component_name.to_s
      end

      def component_for(card)
        @components.fetch(card.reviewable_type, "Srs::CardFacesComponent").constantize
      end

      def registered
        @components.dup
      end
    end
  end
end
