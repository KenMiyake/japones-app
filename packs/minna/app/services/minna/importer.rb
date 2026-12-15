# typed: false

module Minna
  # Importa las lecciones de la guía (Material-Japones/lecciones/L*.md) a la app.
  #
  #   Minna::Importer.call(source_dir: "/material-japones")
  #
  # Por cada lección crea sus secciones (Kanji, Vocabulario, Checklist, Gramática, Mapa) y sus
  # entradas.
  # Es idempotente y no destructivo, como los seeds: crea lo que falta y nunca sobrescribe
  # lo que ya existe (ni lo editado en la app, ni las casillas marcadas). Así se puede
  # volver a correr cuando la guía tenga lecciones nuevas.
  #
  # De paso completa kanji_study, solo donde está vacío: la lección, el significado y las
  # lecturas de los kanji que ya existen, y crea las palabras del vocabulario que tienen
  # lectura. No crea kanji nuevos: un kanji de la guía que no está en la app queda en la
  # sección, sin enlazar. Toda palabra enlazada al vocabulario de una lección tiene su
  # tarjeta Leer (también las que se enlazaron antes de existir estas tarjetas).
  class Importer
    SECTIONS = [
      { key: "kanji", title: "Kanji", type: KanjiSection },
      { key: "vocabulary", title: "Vocabulario", type: VocabularySection },
      { key: "checklist", title: "Checklist", type: ChecklistSection },
      # Al final: las secciones ya importadas conservan su posición.
      { key: "grammar", title: "Gramática", type: GrammarSection },
      { key: "map", title: "Mapa", type: MapSection }
    ].freeze

    Result = Data.define(:lessons, :entries_created, :words_created, :kanji_completed, :word_cards_created, :warnings)

    def self.call(...)
      new(...).call
    end

    def initialize(source_dir:)
      @source_dir = Pathname(source_dir)
    end

    def call
      files = Dir[@source_dir.join("lecciones", "L*.md")].sort
      raise ArgumentError, "no hay lecciones en #{@source_dir.join('lecciones')}" if files.empty?

      @entries_created = @words_created = @kanji_completed = 0
      @warnings = []
      lessons = files.map { |path| GuideParser.parse_file(path) }.sort_by(&:number)

      @resolver = ReadingResolver.new(known: known_readings(lessons), kun_lookup: kun_lookup(lessons))
      ApplicationRecord.transaction do
        lessons.each { |guide| import_lesson(guide) }
        resolve_pending_readings
        @word_cards_created = sync_word_cards
      end

      Result.new(lessons: lessons.map { |guide| format("L%02d", guide.number) },
                 entries_created: @entries_created, words_created: @words_created,
                 kanji_completed: @kanji_completed, word_cards_created: @word_cards_created,
                 warnings: @warnings.uniq)
    end

    private

    def import_lesson(guide)
      lesson = ::Lesson.find_or_create_by!(number: guide.number)
      lesson.update!(title: guide.title) if lesson.title.blank?

      sections = SECTIONS.each_with_index.to_h do |spec, position|
        [ spec[:key], LessonSection.ensure!(lesson:, position:, **spec).sectionable ]
      end

      import_kanji(sections["kanji"], guide.kanji, lesson)
      import_vocabulary(sections["vocabulary"], guide, lesson)
      import_checklist(sections["checklist"], guide.checklist)
      import_grammar(sections["grammar"], guide.grammar)
      import_map(sections["map"], guide.map)
    end

    def import_kanji(section, rows, lesson)
      rows.each_with_index do |row, position|
        entry = section.entries.find_or_initialize_by(character: row.character)
        if entry.new_record?
          entry.assign_attributes(row.to_h.except(:character).merge(position:))
          @entries_created += 1
        end
        entry.kanji ||= KanjiStudy::Kanji.find_by(character: row.character)
        entry.save!
        complete_kanji(entry.kanji, row, lesson) if entry.kanji
      end
    end

    # Completa en kanji_study lo que está vacío. Las lecturas solo si no tiene ninguna.
    def complete_kanji(kanji, row, lesson)
      kanji.lesson ||= lesson
      kanji.meaning_es ||= row.meaning_es
      on = KanjiStudy::GuideReadings.on(row.on_text)
      kun = KanjiStudy::GuideReadings.kun(row.kun_text)
      add_readings = kanji.readings.empty? && (on.present? || kun.present?)
      if add_readings
        kanji.on_readings_text = on
        kanji.kun_readings_text = kun
      end
      return unless kanji.changed? || add_readings

      if kanji.save
        @kanji_completed += 1
      else
        @warnings << "#{lesson.code} #{kanji.character}: #{kanji.errors.full_messages.to_sentence}"
      end
    end

    # Lo que va entre paréntesis en un término ("料理 (をする)") pasa a la nota.
    def import_vocabulary(section, guide, lesson)
      position = section.entries.maximum(:position).to_i
      { "verbs" => guide.verbs, "high_frequency" => guide.high_frequency }.each do |group, terms|
        terms.each do |term|
          extra = term.raw.scan(/[（(]([^)）]*)[)）]/).flatten.map { |text| "(#{text})" }
          term_text, reading = @resolver.resolve(term.raw.gsub(/\s*[（(][^)）]*[)）]\s*/, ""))
          next if term_text.blank?

          entry = section.entries.find_or_initialize_by(group:, term: term_text)
          if entry.new_record?
            note = [ *extra, term.note ].compact_blank.join(" · ").presence
            entry.assign_attributes(reading:, meaning_es: term.meaning_es, note:, position: position += 1)
            entry.save!
            @entries_created += 1
          end
          link_word(entry, lesson) if entry.reading.present?
        end
      end
    end

    def link_word(entry, lesson)
      return if entry.word

      existed = KanjiStudy::Word.exists?(text: entry.term, reading: entry.reading)
      @words_created += 1 if entry.link_word!(lesson:) && !existed
    end

    # Al final, con lo aprendido en todas las lecciones (現金 sin furigana en L03 la trae en
    # L07), completa las lecturas que quedaron vacías. Lo que siga sin lectura es un aviso.
    def resolve_pending_readings
      VocabularyEntry.where(reading: nil).includes(vocabulary_section: { lesson_section: :lesson }).find_each do |entry|
        lesson = entry.vocabulary_section.lesson
        _text, reading = @resolver.resolve(entry.term)
        if reading
          entry.update!(reading:)
          link_word(entry, lesson)
        else
          @warnings << "#{lesson.code} #{entry.term}: sin lectura (complétala en la app)"
        end
      end
    end

    # Tarjeta Leer de cada palabra del vocabulario. Idempotente: devuelve cuántas creó.
    def sync_word_cards
      words = KanjiStudy::Word.where(id: VocabularyEntry.where.not(word_id: nil).select(:word_id))
      words.find_each.count { |word| KanjiStudy::CardSync.sync_word(word).previously_new_record? }
    end

    # Lecturas que ya se conocen: las palabras de kanji_study y los compuestos de las tablas
    # de kanji de la guía ("切手[きって]").
    def known_readings(lessons)
      known = KanjiStudy::Word.pluck(:text, :reading).to_h
      lessons.flat_map(&:kanji).each do |row|
        row.compounds.to_s.scan(/([^\s、,\[\]]+)\[([^\]]+)\]/) do |text, reading|
          known[text] ||= reading if text.match?(/\A\p{Han}+\z/)
        end
      end
      known
    end

    # Lecturas kun para deducir verbos sin furigana (貸す → か·す): primero las de las tablas
    # de kanji de la guía ("か(す)"), y si no, las registradas en kanji_study.
    def kun_lookup(lessons)
      guide = Hash.new { |hash, key| hash[key] = {} }
      lessons.flat_map(&:kanji).each do |row|
        row.kun_text.to_s.scan(/(\p{Hiragana}+)\((\p{Hiragana}+)\)/) do |kana, okurigana|
          guide[row.character][okurigana] ||= kana
        end
      end
      ->(character, okurigana) { guide.dig(character, okurigana) || ReadingResolver.registered_kun(character, okurigana) }
    end

    # Solo si está vacía: no pisa lo que se haya editado.
    def import_grammar(section, text)
      section.update!(body: text) if section.body.blank? && text.present?
    end

    # Resumen y objetivos, solo si están vacíos. Los puntos que faltan se crean; los que ya
    # existen no se tocan, para no pisar el estado (🟢 / 🟡 / 🔴) que se cambie en la app.
    def import_map(section, map)
      return unless map

      section.summary = map.summary if section.summary.blank?
      section.goals = map.goals if section.goals.blank?
      section.save! if section.changed?

      map.points.each_with_index do |row, position|
        point = section.points.find_or_initialize_by(point: row.point)
        next if point.persisted?

        point.update!(level: row.level, status: row.status, note: row.note, position:)
        @entries_created += 1
      end
    end

    def import_checklist(section, rows)
      rows.each_with_index do |row, position|
        item = section.items.find_or_initialize_by(text: row.text)
        next if item.persisted?

        item.update!(group: row.group, position:, checked_at: (Time.current if row.checked))
        @entries_created += 1
      end
    end
  end
end
