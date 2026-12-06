# typed: true

module Minna
  # Cómo va una lección (ADR 0009, ficha 0009). Está hecha si se dio por hecha a mano o si
  # tiene contenido, el checklist está completo y no le quedan tarjetas sin ver. Una lección
  # sin contenido solo está hecha si se marca a mano (se estudió con el libro).
  #
  #   progress = Minna::LessonProgress.new(lesson)
  #   progress.done?      # => false
  #   progress.missing    # => ["2 tarjetas por ver", "3 casillas del checklist"]
  #   progress.checklist  # => [4, 17] (marcadas, total)
  class LessonProgress
    attr_reader :lesson

    # content: si se sabe de antemano si tiene secciones (el Inicio lo pide de una vez).
    # cards: las LessonCards ya cargadas (la página de la lección las tiene).
    def initialize(lesson, now: Time.current, content: nil, cards: nil)
      @lesson = lesson
      @now = now
      @content = content
      @cards = cards
    end

    def content?
      @content = LessonSection.of_lesson(lesson).exists? if @content.nil?
      @content
    end

    def done?
      return @done if defined?(@done)

      @done = lesson.marked_done? || (content? && missing.empty?)
    end

    def done_automatically?
      content? && missing.empty?
    end

    def missing
      @missing ||= begin
        list = []
        unseen = cards.counts[:new]
        list << "#{unseen} #{unseen == 1 ? 'tarjeta' : 'tarjetas'} por ver" if unseen.positive?
        unchecked = checklist.last - checklist.first
        list << "#{unchecked} #{unchecked == 1 ? 'casilla' : 'casillas'} del checklist" if unchecked.positive?
        list
      end
    end

    def checklist
      @checklist ||= begin
        items = ChecklistItem.where(checklist_section_id: LessonSection.of_lesson(lesson)
                               .where(sectionable_type: ChecklistSection.name).select(:sectionable_id))
        [ items.where.not(checked_at: nil).count, items.count ]
      end
    end

    def vocabulary_count
      VocabularyEntry.where(vocabulary_section_id: LessonSection.of_lesson(lesson)
                        .where(sectionable_type: VocabularySection.name).select(:sectionable_id)).count
    end

    def cards
      @cards ||= LessonCards.new(lesson, now: @now)
    end
  end
end
