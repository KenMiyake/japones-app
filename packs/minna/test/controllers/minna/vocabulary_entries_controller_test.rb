# typed: false

require "test_helper"

module Minna
  class VocabularyEntriesControllerTest < ActionDispatch::IntegrationTest
    setup do
      Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))
      @entry = VocabularyEntry.find_by!(term: "料理")
    end

    test "con la lectura, la entrada se enlaza con una palabra nueva y su tarjeta" do
      get edit_vocabulary_entry_path(@entry)
      assert_response :success

      assert_difference -> { KanjiStudy::Word.count }, 1 do
        patch vocabulary_entry_path(@entry), params: { vocabulary_entry: { reading: "りょうり" } }
      end

      assert_redirected_to lesson_path(lessons(:l08), anchor: "vocabulary_entry_#{@entry.id}")
      word = @entry.reload.word
      assert_equal [ "料理", "りょうり", "Cocinar", lessons(:l08) ], [ word.text, word.reading, word.meaning_es, word.lesson ]
      assert_equal [ "read" ], word.srs_cards.pluck(:card_type), "con su tarjeta Leer para la lección"
    end

    test "una lectura que no es kana no se guarda" do
      patch vocabulary_entry_path(@entry), params: { vocabulary_entry: { reading: "ryouri" } }

      assert_response :unprocessable_content
      assert_nil @entry.reload.reading
    end
  end
end
