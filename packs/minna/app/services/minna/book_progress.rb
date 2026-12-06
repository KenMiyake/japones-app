# typed: true

module Minna
  # El avance de un libro (decisión de Ken: lecciones hechas / lecciones del libro, con
  # cuántas tienen guía al lado, para que el % no esconda que faltan contenidos).
  #
  #   book = Minna::BookProgress.new(Book::MINNA_I)
  #   book.percent        # => 8
  #   book.done_count     # => 2
  #   book.with_content   # => 8
  #   book.lessons        # => [Item(lesson:, done:, content:), …] en orden
  class BookProgress
    Item = Data.define(:lesson, :done, :content)

    attr_reader :book

    def initialize(book, now: Time.current)
      @book = book
      @now = now
    end

    def lessons
      @lessons ||= begin
        with_content = LessonSection.distinct.pluck(:lesson_id).to_set
        book.lessons.map do |lesson|
          content = with_content.include?(lesson.id)
          Item.new(lesson:, content:, done: LessonProgress.new(lesson, now: @now, content:).done?)
        end
      end
    end

    def done_count
      lessons.count(&:done)
    end

    def with_content
      lessons.count(&:content)
    end

    def percent
      (done_count * 100.0 / book.size).round
    end
  end
end
