# typed: true

module KanjiStudy
  # Cara de la tarjeta Distinguir de un grupo (registrado en Srs::CardFaces): los
  # significados (y la pista) → cada kanji con su significado y sus lecturas.
  class ConfusableGroupCardFacesComponent < Srs::CardFacesComponent
    def self.type_label(card)
      I18n.t("kanji_study.card_types.#{card.card_type}")
    end

    def self.short_label(card)
      card.reviewable.label
    end

    def call
      front? ? front : back
    end

    private

    def group
      reviewable
    end

    def kanjis
      @kanjis ||= group.kanjis.includes(:readings).to_a
    end

    def front
      safe_join([
        tag.p("¿Cuál es cuál?", class: "text-sm text-nezumi"),
        tag.ul(class: "mt-4 space-y-2 text-2xl font-medium sm:group-data-standalone/review:text-3xl") do
          safe_join(kanjis.map { |kanji| tag.li(kanji.meaning_es || "(sin significado)") })
        end,
        (tag.p(group.hint, class: "mt-5 text-sm italic text-nezumi") if group.hint),
        tag.p("Escríbelos en papel antes de girar.", class: "mt-5 text-sm text-nezumi")
      ].compact)
    end

    def back
      tag.ul(class: "flex flex-wrap justify-center gap-6") do
        safe_join(kanjis.map do |kanji|
          tag.li(class: "w-28 sm:group-data-standalone/review:w-32") do
            safe_join([
              tag.span(kanji.character, lang: "ja", class: "kanji-guide mx-auto grid size-20 place-items-center border border-sumi/15 " \
                                                           "bg-white/70 font-kanji text-5xl sm:group-data-standalone/review:size-28 " \
                                                           "sm:group-data-standalone/review:text-7xl"),
              tag.p(kanji.meaning_es, class: "mt-2 text-sm font-medium"),
              tag.p(kanji.readings.map(&:to_s).join("、"), class: "font-kanji text-xs text-nezumi")
            ])
          end
        end)
      end
    end
  end
end
