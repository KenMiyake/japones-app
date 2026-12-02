# typed: false

require "test_helper"
require "rake"

module KanjiStudy
  class MnemonicsTaskTest < ActiveSupport::TestCase
    setup do
      Rails.application.load_tasks unless Rake::Task.task_defined?("kanji_study:mnemonics")
      Rake::Task["kanji_study:mnemonics"].reenable
    end

    test "kanji_study:mnemonics carga solo las mnemotecnias y no toca las tarjetas" do
      chi = Kanji.create!(character: "地")
      # Tarjeta sin repasar de un kanji sin semana: CardSync.sync_all (db:seed) la borraría.
      card = Srs::Card.create!(reviewable: chi, card_type: "read")

      assert_output(/Mnemotecnias cargadas: 1/) { Rake::Task["kanji_study:mnemonics"].invoke }

      assert_equal "土 a secas, la tierra.", chi.reload.mnemonic
      assert Srs::Card.exists?(card.id)
    end
  end
end
