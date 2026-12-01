# typed: false

module KanjiStudy
  # Completa los kanji y los grupos para distinguir con la guía (repo Material-Japones):
  #
  #   KanjiStudy::GuideImporter.call(source_dir: "/material-japones")
  #
  # - Kanji (kanji/anki/kanji.txt): clave, palabra ancla, frase de ejemplo, historia
  #   (mnemotecnia), significado, lecturas y lección. Solo rellena lo que está vacío: nunca
  #   pisa lo escrito en la app (las lecturas, solo si el kanji no tiene ninguna). No crea
  #   kanji: los de la guía que no están en la app se avisan.
  # - Grupos (kanji/metodo.md §5): crea las familias que no existen, por confirmar y en la
  #   semana en la que ya se conocen todos sus kanji. Una familia que comparte dos o más kanji
  #   con un grupo existente ya está cubierta y no se toca (el grupo puede haberse partido a
  #   propósito: 間/聞 y 開/閉 en vez de 間/聞/問/開/閉).
  # - Un grupo por confirmar pasa a modo tarjeta cuando la guía ya exporta su tarjeta
  #   Distinguir (en kanji.txt cada kanji del grupo tiene a los demás como «Parecidos»). Los
  #   grupos en papel no se tocan: es una decisión tomada en la app.
  #
  # Idempotente: se puede volver a correr cuando la guía tenga lecciones nuevas. Como no
  # recuerda qué hizo antes, una familia borrada en la app se vuelve a crear y un campo
  # vaciado a propósito se vuelve a rellenar.
  class GuideImporter
    KANJI_FILE = "kanji/anki/kanji.txt"
    METHOD_FILE = "kanji/metodo.md"

    # Campo del kanji => campo de kanji.txt, en bloques que van juntos: un bloque se
    # rellena solo si está entero vacío (una palabra ancla escrita en la app no se mezcla
    # con la lectura de la guía). El significado se toma de la clave si falta.
    FIELD_BLOCKS = [
      { keyword: :keyword },
      { meaning_es: :keyword },
      { mnemonic: :story },
      { anchor_word: :anchor_word, anchor_reading: :anchor_reading },
      { example_sentence: :sentence, example_cloze: :cloze, example_translation: :translation }
    ].freeze

    Result = Data.define(:kanji_completed, :kanji_not_in_app, :groups_created, :groups_covered,
                         :groups_to_card, :reference_kanji, :warnings)

    def self.call(...)
      new(...).call
    end

    def initialize(source_dir:)
      @source_dir = Pathname(source_dir)
    end

    def call
      parsed = GuideKanjiParser.parse_file(guide_file(KANJI_FILE))
      rows = parsed.rows
      families = ConfusableFamiliesParser.parse_file(guide_file(METHOD_FILE))
      @kanji_completed = 0
      @groups_created = []
      @groups_covered = []
      @groups_to_card = []
      @reference_kanji = []
      @warnings = parsed.warnings.dup

      ApplicationRecord.transaction do
        create_groups(families) # antes que los kanji: así se completan también los de referencia que cree
        @kanji_not_in_app = complete_kanji(rows)
        promote_groups_to_card(rows)
      end

      Result.new(kanji_completed: @kanji_completed, kanji_not_in_app: @kanji_not_in_app,
                 groups_created: @groups_created, groups_covered: @groups_covered,
                 groups_to_card: @groups_to_card, reference_kanji: @reference_kanji, warnings: @warnings)
    end

    private

    def guide_file(relative)
      path = @source_dir.join(relative)
      raise ArgumentError, "no encuentro #{path}" unless path.file?

      path
    end

    # Devuelve los kanji de la guía que no están en la app.
    def complete_kanji(rows)
      kanjis = Kanji.includes(:readings).where(character: rows.map(&:character)).index_by(&:character)
      lessons = ::Lesson.all.index_by(&:number)

      rows.filter_map do |row|
        kanji = kanjis[row.character] or next row.character
        complete(kanji, row, lessons[row.lesson_number])
        nil
      end
    end

    def complete(kanji, row, lesson)
      FIELD_BLOCKS.each do |block|
        next unless block.keys.all? { |attribute| kanji[attribute].blank? }

        block.each { |attribute, field| kanji[attribute] = row.public_send(field) }
      end
      kanji.lesson ||= lesson
      on = GuideReadings.on(row.on_text)
      kun = GuideReadings.kun(row.kun_text)
      add_readings = kanji.readings.empty? && (on.present? || kun.present?)
      if add_readings
        kanji.on_readings_text = on
        kanji.kun_readings_text = kun
      end
      return unless kanji.changed? || add_readings

      if kanji.save
        @kanji_completed += 1
      else
        @warnings << "#{kanji.character}: #{kanji.errors.full_messages.to_sentence}"
      end
    end

    def create_groups(families)
      existing = ConfusableGroup.includes(:kanjis).map { |group| group.kanjis.map(&:character) }

      families.each do |family|
        covering = existing.select { |characters| (characters & family).size >= 2 }
        if covering.any?
          @groups_covered << family.join("/") unless covering.any? { |characters| characters.sort == family.sort }
          next
        end

        group = ConfusableGroup.create!(characters: family.join("/"), plan_week: week_for(family))
        existing << family
        @groups_created << group.label
        @reference_kanji.concat(group.created_kanjis.map(&:character))
      end
    end

    # La semana en la que ya se conocen todos los kanji del plan que tiene la familia.
    def week_for(family)
      Kanji.where(character: family).includes(:plan_week).filter_map(&:plan_week).max_by(&:position)
    end

    def promote_groups_to_card(rows)
      similar = rows.to_h { |row| [ row.character, row.similar ] }

      ConfusableGroup.practice_pending.includes(:kanjis).find_each do |group|
        characters = group.kanjis.map(&:character)
        exported = characters.all? do |character|
          (characters - [ character ]).all? { |other| similar.fetch(character, []).include?(other) }
        end
        next unless exported

        group.update!(practice_mode: :card)
        @groups_to_card << group.label
      end
    end
  end
end
