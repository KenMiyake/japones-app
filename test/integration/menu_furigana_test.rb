# typed: false

require "test_helper"

class MenuFuriganaTest < ActionDispatch::IntegrationTest
  test "el menú lleva furigana, activado por defecto" do
    get plan_weeks_path

    assert_select "body[data-furigana]"
    # Cada kanji con su lectura, centrada sobre él.
    assert_select "aside#sidebar .menu-ruby", /復/ do |rubies|
      repaso = rubies.find { |ruby| ruby.text.include?("復") }
      assert_equal %w[ふく しゅう], repaso.css(".menu-ruby-rt").map(&:text)
    end
    assert_select "aside#sidebar .menu-ruby-base .menu-ruby-rt[aria-hidden=true]", "けい"
    assert_select "#menu_furigana_toggle[aria-checked=true][data-action='furigana#toggle']", /Furigana del menú/
  end

  test "apagado con la cookie, el body no lleva data-furigana" do
    cookies[:menu_furigana] = "0"

    get plan_weeks_path

    assert_select "body[data-furigana]", count: 0
    assert_select "#menu_furigana_toggle[aria-checked=false]", /No/
  end

  test "las secciones sin lectura conocida (las lecciones L01…) quedan igual" do
    assert_equal "L01", ApplicationController.helpers.menu_kanji("L01")
  end
end
