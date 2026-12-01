# typed: false

module Srs
  # Después de responder o deshacer se vuelve a `return_to` si apunta a esta misma app (para
  # repasar desde una lección), y si no, a la sesión de repaso.
  module ReturnTo
    private

    def return_path
      url_from(params[:return_to]) || review_path
    end
  end
end
