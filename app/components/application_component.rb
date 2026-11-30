# typed: true

# Base de los componentes de la app (ViewComponent). Ver app/components/README.md.
class ApplicationComponent < ViewComponent::Base
  private

  # Une clases de Tailwind, ignorando las vacías: classes("p-4", extra) → "p-4 mb-8"
  def classes(*list)
    list.flatten.compact_blank.join(" ")
  end
end
