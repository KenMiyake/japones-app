# typed: true

module KanjiStudy
  # Sanguijuelas: los kanji que se fallan una y otra vez, con su mnemotecnia y un acceso
  # directo para reescribirla. Se calculan del historial de repaso (ver LeechKanjis).
  class LeechKanjisController < ApplicationController
    def index
      @rows = LeechKanjis.new.rows
    end
  end
end
