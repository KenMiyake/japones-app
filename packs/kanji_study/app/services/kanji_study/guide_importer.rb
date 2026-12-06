# typed: false

require "csv"

module KanjiStudy
  # Completa los kanji y los grupos para distinguir con la guía (repo Material-Japones):
  #
  #   KanjiStudy::GuideImporter.call(source_dir: "/material-japones")
  #
  # - Kanji (kanji/anki/kanji.txt): clave, palabra ancla, frase de ejemplo, historia
  #   (mnemotecnia), significado, lecturas y lección. Solo rellena lo que está vacío: nunca
  #   pisa lo escrito en la app (las lecturas, solo si el kanji no tiene ninguna). Los kanji
  #   de la guía que no están en la app se crean como kanji de referencia: sin semana del
  #   plan y, por tanto, sin tarjetas.
  # - Grupos extra del repo (db/seeds/confusable_groups_extra.csv): los pares que la app
  #   practica y que el §5 de la guía no tiene, o tiene de otra forma (日/目 aparte de
  #   日/目/白, 千/干 en papel), con su semana y su modo. Van antes que el §5 para que una
  #   base nueva salga igual que la que ya existía. Se crean solo si no hay un grupo con
  #   esos mismos kanji; uno existente no se toca.
  # - Grupos de la guía (kanji/metodo.md §5): crea las familias que no existen, por confirmar
  #   y en la semana en la que ya se conocen todos sus kanji. Una familia que comparte dos o
  #   más kanji con un grupo existente ya está cubierta y no se toca (el grupo puede haberse
  #   partido a propósito: 間/聞 y 開/閉 en vez de 間/聞/問/開/閉).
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
    EXTRA_GROUPS_CSV = Rails.root.join("db/seeds/confusable_groups_extra.csv")
    PRACTICE_MODES = { "sí" => "card", "si" => "card", "papel" => "paper", "por confirmar" => "pending" }.freeze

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

    Result = Data.define(:kanji_completed, :kanji_created, :groups_created, :groups_covered,
                         :groups_to_card, :reference_kanji, :warnings)

    def self.call(...)
      new(...).call
    end

    def initialize(source_dir:, extra_groups_csv: EXTRA_GROUPS_CSV)
      @source_dir = Pathname(source_dir)
      @extra_groups_csv = extra_groups_csv
    end

    def call
      parsed = GuideKanjiParser.parse_file(guide_file(KANJI_FILE))
      rows = parsed.rows
      families = ConfusableFamiliesParser.parse_file(guide_file(METHOD_FILE))
      @kanji_completed = 0
      @kanji_created = []
      @groups_created = []
      @groups_covered = []
      @groups_to_card = []
      @reference_kanji = []
      @warnings = parsed.warnings.dup

      ApplicationRecord.transaction do
        @existing_groups = ConfusableGroup.includes(:kanjis).map { |group| group.kanjis.map(&:character) }
        create_extra_groups
        create_groups(families)
        complete_kanji(rows) # después de los grupos: así se completan también los de referencia que creen
        promote_groups_to_card(rows)
      end

      Result.new(kanji_completed: @kanji_completed, kanji_created: @kanji_created,
                 groups_created: @groups_created, groups_covered: @groups_covered,
                 groups_to_card: @groups_to_card, reference_kanji: @reference_kanji, warnings: @warnings)
    end

    private

    def guide_file(relative)
      path = @source_dir.join(relative)
      raise ArgumentError, "no encuentro #{path}" unless path.file?

      path
    end

    def complete_kanji(rows)
      kanjis = Kanji.includes(:readings).where(character: rows.map(&:character)).index_by(&:character)
      lessons = ::Lesson.all.index_by(&:number)

      rows.each do |row|
        kanji = kanjis[row.character] || Kanji.new(character: row.character)
        complete(kanji, row, lessons[row.lesson_number])
      end
    end

    def complete(kanji, row, lesson)
      new_kanji = kanji.new_record?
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

      if !kanji.save
        @warnings << "#{kanji.character}: #{kanji.errors.full_messages.to_sentence}"
      elsif new_kanji
        @kanji_created << kanji.character
      else
        @kanji_completed += 1
      end
    end

    # Mismo formato que tenía db/seeds/confusable_groups.csv: semana,par,tarjeta.
    # No se crea si ya hay un grupo que contiene todos sus kanji: el mismo grupo, o uno que
    # Ken amplió en la app (白/百 → 白/百/首). Por eso los pares van antes que sus
    # ampliaciones en el archivo (間/聞 antes que 問/間/聞) y el archivo antes que el §5.
    def create_extra_groups
      CSV.foreach(@extra_groups_csv, headers: true, encoding: "UTF-8") do |row|
        characters = row.fetch("par").scan(/\p{Han}/).uniq
        next if @existing_groups.any? { |existing| (characters - existing).empty? }

        code = row.fetch("semana")
        week = PlanWeek.find_by(code:) || missing_week(characters, code)
        create_group(characters, week, parse_practice_mode(row.fetch("tarjeta")))
      end
    end

    # La semana del archivo no existe: se usa la de sus kanji, y se avisa.
    def missing_week(characters, code)
      week = week_for(characters)
      consequence = week ? "se usa #{week.code}" : "queda sin semana y, por tanto, sin tarjeta"
      @warnings << "#{characters.join('/')}: la semana #{code} no existe; #{consequence}"
      week
    end

    def create_groups(families)
      families.each do |family|
        covering = @existing_groups.select { |characters| (characters & family).size >= 2 }
        if covering.any?
          @groups_covered << family.join("/") unless covering.any? { |characters| characters.sort == family.sort }
          next
        end

        create_group(family, week_for(family), "pending")
      end
    end

    def create_group(characters, plan_week, practice_mode)
      group = ConfusableGroup.create!(characters: characters.join("/"), plan_week:, practice_mode:, origin: :guide)
      @existing_groups << characters
      @groups_created << group.label
      @reference_kanji.concat(group.created_kanjis.map(&:character))
    end

    def parse_practice_mode(value)
      PRACTICE_MODES.fetch(value.to_s.strip.downcase) do
        raise ArgumentError, "tarjeta desconocida: #{value.inspect} (se espera sí, papel o por confirmar)"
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
