# typed: false

require "test_helper"

module KanjiStudy
  class DifficultKanjisTest < ActiveSupport::TestCase
    setup do
      @now = Time.zone.local(2026, 11, 24, 10)
      @scheduler = Srs::Scheduler.new
    end

    def card(kanji, type, **attrs)
      Srs::Card.for(kanjis(kanji), type).tap { |c| c.update!(attrs) if attrs.any? }
    end

    test "agrupa Leer y Escribir del mismo kanji en una fila, con sus fallos" do
      read = card(:taberu, :read, state: "review", lapses: 2, new_rank: 10)
      write = card(:taberu, :write, new_rank: 11)
      @scheduler.review!(write, :again, now: @now - 1.day)
      @scheduler.review!(write, :again, now: @now - 1.hour)

      rows = DifficultKanjis.new(now: @now).rows

      assert_equal 1, rows.size
      row = rows.first
      assert_equal kanjis(:taberu), row.kanji
      assert_equal [ read, write ], row.cards
      assert_equal 0, row.recent_agains(read)
      assert_equal 2, row.recent_agains(write)
      assert_equal 2, row.lapses
      assert_equal 2, row.recent_agains
      assert_equal 1, DifficultKanjis.new(now: @now).count
    end

    test "solo trae las tarjetas difíciles (leeches) del kanji y ordena por olvidos" do
      card(:taberu, :read, state: "review", lapses: 2)
      card(:taberu, :write) # sin fallos: no aparece
      card(:aida, :read, state: "review", lapses: 3)

      rows = DifficultKanjis.new(now: @now).rows

      assert_equal %w[間 食], rows.map { |row| row.kanji.character }
      assert_equal [ "read" ], rows.last.cards.map(&:card_type)
    end

    test "a igualdad de olvidos, primero el más fallado en los últimos 7 días" do
      @scheduler.review!(card(:taberu, :read), :again, now: @now - 1.day)
      aida = card(:aida, :read)
      @scheduler.review!(aida, :again, now: @now - 2.days)
      @scheduler.review!(aida, :again, now: @now - 1.day)

      assert_equal %w[間 食], DifficultKanjis.new(now: @now).rows.map { |row| row.kanji.character }
    end

    test "un again de hace más de 7 días ya no cuenta" do
      @scheduler.review!(card(:taberu, :read), :again, now: @now - 8.days)

      assert_empty DifficultKanjis.new(now: @now).rows
      assert_equal 0, DifficultKanjis.new(now: @now).count
    end

    test "ignora las tarjetas que no son de kanji (p. ej. los grupos para distinguir)" do
      Srs::Card.for(confusable_groups(:hito_taberu), :distinguish).update!(state: "review", lapses: 5)

      assert_empty DifficultKanjis.new(now: @now).rows
    end
  end
end
