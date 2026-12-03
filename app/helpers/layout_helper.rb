# typed: true

# Piezas del layout que comparten todas las páginas.
module LayoutHelper
  # Un solo contenedor (D8): el de <main> y el de la barra superior, para que todas las
  # pantallas tengan el mismo borde izquierdo.
  CONTAINER = "mx-auto w-full max-w-6xl px-4 sm:px-6 lg:px-12"

  # Columna de las vistas de foco (inicio, repaso), centrada dentro del contenedor.
  FOCUS_COLUMN = "mx-auto w-full max-w-2xl"

  EDITING_COOKIE = "editing"

  # Modo edición (D4): lo de crear, editar y borrar lleva data-edit-only y queda oculto hasta
  # que se activa el interruptor «Editar» de la barra superior. El estado vive en una cookie
  # de sesión (controlador edit-mode) y el servidor lo pone en <body data-editing>, para que
  # no haya parpadeo al navegar. El interruptor solo se ve si la página tiene algo editable
  # (CSS con :has, en app/assets/tailwind/application.css). En el móvil la edición sigue
  # oculta (ADR 0008).
  def editing?
    T.unsafe(self).cookies[EDITING_COOKIE] == "1"
  end
end
