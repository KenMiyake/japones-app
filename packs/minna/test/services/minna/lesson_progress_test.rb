# typed: false

require "test_helper"

module Minna
  class LessonProgressTest < ActiveSupport::TestCase
    setup do
      Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide")) # L08
      KanjiStudy::CardSync.sync_all
    end

    test "una lección con checklist incompleto y tarjetas por ver no está hecha y dice qué falta" do
      progress = LessonProgress.new(lessons(:l08))

      assert progress.content?
      assert_not progress.done?
      assert_equal [ 1, 3 ], progress.checklist
      assert_includes progress.missing, "2 casillas del checklist"
      assert(progress.missing.any? { |item| item.include?("por ver") })
    end

    test "está hecha con el checklist completo y ninguna tarjeta sin ver" do
      ChecklistItem.update_all(checked_at: Time.current)
      Srs::Card.update_all(state: "review")

      assert LessonProgress.new(lessons(:l08)).done?
    end

    test "marcada a mano está hecha, aunque no tenga contenido" do
      progress = LessonProgress.new(lessons(:l09))
      assert_not progress.content?
      assert_not progress.done?

      lessons(:l09).update!(completed_at: Time.current)

      assert LessonProgress.new(lessons(:l09)).done?
    end

    test "la lección que toca: la primera sin hacer desde la semana actual" do
      travel_to Date.new(2026, 12, 9) do # S4: L08–L09
        assert_equal lessons(:l08), CurrentLesson.call.lesson

        lessons(:l08).update!(completed_at: Time.current)
        assert_equal lessons(:l09), CurrentLesson.call.lesson
      end
    end

    test "fuera del calendario, la primera sin hacer del libro" do
      travel_to Date.new(2026, 1, 1) do
        assert_equal lessons(:l01), CurrentLesson.call.lesson
      end
    end
  end
end
