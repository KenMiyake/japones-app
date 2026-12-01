# typed: false

require "test_helper"
require Rails.root.join("db/migrate/20261201100100_promote_kasu_kariru_group_to_card")

class PromoteKasuKariruGroupToCardTest < ActiveSupport::TestCase
  def migrate
    ActiveRecord::Migration.suppress_messages { PromoteKasuKariruGroupToCard.new.up }
  end

  test "pasa 貸/借 de papel a tarjeta, con su tarjeta Distinguir, y es idempotente" do
    kasu = KanjiStudy::ConfusableGroup.create!(characters: "貸/借", plan_week: plan_weeks(:s1), practice_mode: :paper)

    2.times { migrate }

    assert kasu.reload.practice_card?
    assert_equal 1, Srs::Card.where(reviewable: kasu, card_type: "distinguish").count
  end

  test "no toca 貸/借 si no está en papel, ni otros grupos en papel" do
    kasu = KanjiStudy::ConfusableGroup.create!(characters: "貸/借", practice_mode: :pending)
    other = KanjiStudy::ConfusableGroup.create!(characters: "千/干", practice_mode: :paper)

    migrate

    assert kasu.reload.practice_pending?
    assert other.reload.practice_paper?
  end
end
