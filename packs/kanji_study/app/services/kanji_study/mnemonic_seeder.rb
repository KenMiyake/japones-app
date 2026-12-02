# typed: true

require "csv"

module KanjiStudy
  # Carga mnemotecnias de db/seeds/mnemonics.csv (columnas "kanji" y "mnemotecnia").
  #
  # Idempotente y no destructivo: solo escribe en los kanji que existen y no tienen
  # mnemotecnia; lo que ya se escribió desde la app no se toca. Las filas sin mnemotecnia
  # se saltan. Corre en bin/rails db:seed y, sola, con bin/rails kanji_study:mnemonics.
  class MnemonicSeeder
    DEFAULT_CSV = Rails.root.join("db/seeds/mnemonics.csv")

    Result = Data.define(:written, :skipped)

    def self.call(...)
      new(...).call
    end

    def initialize(csv_path: DEFAULT_CSV)
      @csv_path = csv_path
    end

    def call
      written = skipped = 0

      ApplicationRecord.transaction do
        CSV.foreach(@csv_path, headers: true, encoding: "UTF-8") do |row|
          character, mnemonic = row.to_h.values_at("kanji", "mnemotecnia")
          kanji = Kanji.find_by(character: character.to_s.strip)
          if mnemonic.blank? || kanji.nil? || kanji.mnemonic.present?
            skipped += 1
          else
            kanji.update!(mnemonic:)
            written += 1
          end
        end
      end

      Result.new(written:, skipped:)
    end
  end
end
