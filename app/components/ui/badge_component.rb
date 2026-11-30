# typed: true

module Ui
  # Insignia pequeña: render Ui::BadgeComponent.new("provisional", tone: :warning)
  # (o el atajo del helper: badge "provisional", tone: :warning).
  class BadgeComponent < ApplicationComponent
    TONES = {
      neutral: "bg-sumi/[0.04] text-nezumi ring-sumi/15",
      accent: "bg-shu/[0.07] text-shu ring-shu/30",
      warning: "bg-kincha/[0.07] text-kincha ring-kincha/30",
      success: "bg-matcha/[0.08] text-matcha ring-matcha/30"
    }.freeze

    def initialize(text, tone: :neutral)
      @text = text
      @tone = TONES.fetch(tone) { raise ArgumentError, "tono desconocido: #{tone.inspect}" }
    end

    def call
      tag.span(@text, class: classes(
        "inline-flex items-center rounded-sm px-2 py-0.5 text-[11px] font-medium tracking-wide ring-1 ring-inset", @tone
      ))
    end
  end
end
