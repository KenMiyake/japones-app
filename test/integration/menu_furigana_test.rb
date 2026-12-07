# typed: false

require "test_helper"

class MenuFuriganaTest < ActionDispatch::IntegrationTest
  test "el menú lleva furigana, al pasar el ratón por defecto" do
    get plan_weeks_path

    assert_select "body[data-furigana=hover]"
    # Cada kanji con su lectura, centrada sobre él.
    assert_select "aside#sidebar .menu-ruby", /復/ do |rubies|
      repaso = rubies.find { |ruby| ruby.text.include?("復") }
      assert_equal %w[ふく しゅう], repaso.css(".menu-ruby-rt").map(&:text)
    end
    assert_select "aside#sidebar .menu-ruby-base .menu-ruby-rt[aria-hidden=true]", "けい"
    assert_select "#menu_furigana", /Furigana del menú/ do
      assert_select "button[role=menuitemradio][data-action='furigana#set']", 3
      assert_select "button[aria-checked=true][data-furigana-mode-param=hover]", "Al pasar el ratón"
    end
  end

  test "el ajuste se recuerda: siempre o nunca" do
    cookies[:menu_furigana] = "always"
    get plan_weeks_path
    assert_select "body[data-furigana=always]"
    assert_select "#menu_furigana button[aria-checked=true]", "Siempre"

    cookies[:menu_furigana] = "never"
    get plan_weeks_path
    assert_select "body[data-furigana=never]"
  end

  test "los valores antiguos de la cookie siguen valiendo" do
    cookies[:menu_furigana] = "0"
    get plan_weeks_path
    assert_select "body[data-furigana=never]"
  end

  test "las secciones sin lectura conocida (las lecciones L01…) quedan igual" do
    assert_equal "L01", ApplicationController.helpers.menu_kanji("L01")
  end
end
