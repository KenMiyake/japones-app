# typed: true

module KanjiStudy
  # Difíciles: los kanji que se fallan una y otra vez, con su mnemotecnia y un acceso
  # directo para reescribirla. Se calculan del historial de repaso (ver DifficultKanjis).
  class DifficultKanjisController < ApplicationController
    def index
      @rows = DifficultKanjis.new.rows
    end
  end
end
