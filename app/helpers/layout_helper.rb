# typed: true

# Piezas del layout que comparten todas las páginas.
module LayoutHelper
  # Un solo contenedor (D8): el de <main> y el de la barra superior, para que todas las
  # pantallas tengan el mismo borde izquierdo.
  CONTAINER = "mx-auto w-full max-w-6xl px-4 sm:px-6 lg:px-12"

  # Columna de las vistas de foco (inicio, repaso), centrada dentro del contenedor.
  FOCUS_COLUMN = "mx-auto w-full max-w-2xl"

  EDIT_MODE_COOKIE = "edit_mode"

  # ¿Está activo el modo edición (D4)? Lee la cookie de sesión edit_mode que escribe el
  # interruptor «Editar» (controlador edit-mode). El layout lo usa para renderizar
  # <body data-editing> y el estado del interruptor, de modo que la página llega ya en el
  # modo correcto. El CSS oculta lo marcado con data-edit-only cuando no está activo.
  def editing?
    T.unsafe(self).cookies[EDIT_MODE_COOKIE] == "1"
  end
end
