# typed: false

require "test_helper"

module Minna
  class LessonCompletionsControllerTest < ActionDispatch::IntegrationTest
    test "da una lección por hecha a mano y lo deshace" do
      get lesson_path(lessons(:l09))
      assert_select "#lesson_status button", "Marcar como hecha"

      post lesson_completion_path(lessons(:l09))
      assert_redirected_to lesson_path(lessons(:l09))
      follow_redirect!
      assert_select "#lesson_status", /Hecha \(marcada a mano\)/
      assert_select "#lesson_status button", "Desmarcar"

      delete lesson_completion_path(lessons(:l09))
      assert_nil lessons(:l09).reload.completed_at
    end

    test "una lección con contenido dice qué le falta" do
      Importer.call(source_dir: Rails.root.join("packs/minna/test/fixtures/files/guide"))

      get lesson_path(lessons(:l08))

      assert_select "#lesson_status", /Falta: .*2 casillas del checklist/
    end
  end
end
