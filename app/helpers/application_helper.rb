# typed: false

module ApplicationHelper
  # Atajo para la insignia más usada: <%= badge "provisional", tone: :warning %>
  # Ver Ui::BadgeComponent (app/components).
  def badge(text, tone: :neutral)
    render Ui::BadgeComponent.new(text, tone:)
  end

  # "16–22 nov" o "30 nov – 6 dic" (o con año si cambia: "28 dic 2026 – 3 ene 2027").
  def date_range(from, to)
    if from.year != to.year
      "#{l(from, format: '%-d %b %Y')} – #{l(to, format: '%-d %b %Y')}"
    elsif from.month != to.month
      "#{l(from, format: '%-d %b')} – #{l(to, format: '%-d %b')}"
    else
      "#{from.day}–#{l(to, format: '%-d %b')}"
    end
  end
end
