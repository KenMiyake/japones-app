# typed: false

require "test_helper"

module KanjiStudy
  class MnemonicSeederTest < ActiveSupport::TestCase
    test "carga las notas de 地, 場 y 階 sin pisar lo ya escrito, y es idempotente" do
      chi = Kanji.create!(character: "地")
      ba = Kanji.create!(character: "場", mnemonic: "Mi propia historia.")

      result = MnemonicSeeder.call

      assert_equal 1, result.written
      assert_equal 2, result.skipped # 場 ya tenía nota y 階 no existe
      assert_equal "土 a secas, la tierra.", chi.reload.mnemonic
      assert_equal "Mi propia historia.", ba.reload.mnemonic

      kai = Kanji.create!(character: "階")
      again = MnemonicSeeder.call
      assert_equal 1, again.written
      assert_match(/gradas/, kai.reload.mnemonic)
      assert_equal "土 a secas, la tierra.", chi.reload.mnemonic
    end

    test "salta las filas sin mnemotecnia" do
      csv = Rails.root.join("tmp/mnemonics_test_#{Process.pid}.csv")
      File.write(csv, "kanji,mnemotecnia\n地,\n場,\"  \"\n")
      Kanji.create!(character: "地")
      Kanji.create!(character: "場")

      result = MnemonicSeeder.call(csv_path: csv)

      assert_equal 0, result.written
      assert_equal 2, result.skipped
      assert_nil Kanji.find_by!(character: "地").mnemonic
    ensure
      FileUtils.rm_f(csv) if csv
    end
  end
end
