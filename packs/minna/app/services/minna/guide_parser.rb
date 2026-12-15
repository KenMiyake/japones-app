# typed: false

module Minna
  # Lee una lección de la guía (Material-Japones/lecciones/LNN.md) y devuelve sus partes
  # importables. No toca la base de datos: el Importer decide qué crear.
  #
  # Secciones que entiende: §1 Mapa (qué cubre, objetivos y el mapeo JLPT con su estado
  # 🟢 / 🟡 / 🔴), §2 Gramática (el Markdown tal cual, sin su encabezado), §4 Kanji
  # curados, §5 Verbos a dominar, §6 Vocabulario (el bloque "Alta frecuencia", en tabla o en
  # lista) y §12 Checklist.
  class GuideParser
    Lesson = Data.define(:number, :title, :map, :grammar, :kanji, :verbs, :high_frequency, :checklist)
    MapInfo = Data.define(:summary, :goals, :points)
    MapPointRow = Data.define(:point, :level, :status, :note)
    KanjiRow = Data.define(:character, :meaning_es, :on_text, :kun_text, :compounds, :why_now, :priority, :jlpt)
    Term = Data.define(:raw, :meaning_es, :note)
    ChecklistRow = Data.define(:group, :text, :checked)

    # El primer emoji de la columna «Estado» del mapeo JLPT (§1).
    MAP_STATUSES = { "🟢" => "green", "🟡" => "yellow", "🔴" => "red" }.freeze

    def self.parse_file(path)
      new(File.read(path, encoding: "UTF-8")).parse
    end

    def initialize(markdown)
      @markdown = markdown.delete("\r")
    end

    def parse
      number, title = heading
      Lesson.new(number:, title:, map: map_info, grammar: section(2).strip.presence, kanji: kanji_rows, verbs: verb_terms,
                 high_frequency: high_frequency_terms, checklist: checklist_rows)
    end

    private

    # "# Lección 7 — Con qué, dar y recibir" → [7, "Con qué, dar y recibir"]
    def heading
      match = @markdown.match(/^#\s+Lecci[oó]n\s+(\d+)\s*[—–-]\s*(.+)$/) or
        raise ArgumentError, "no encuentro el título «# Lección N — tema»"
      [ match[1].to_i, match[2].strip ]
    end

    def section(number)
      @markdown[/^##\s+#{number}\.[^\n]*\n(.*?)(?=^##\s+\d+\.|\z)/m, 1].to_s
    end

    # §1: «**Qué cubre.** texto», la lista bajo «**Al terminar deberías poder:**» y la tabla
    # «Mapeo JLPT» (Punto | Nivel | Estado). nil si la lección no tiene §1.
    def map_info
      text = section(1)
      return nil if text.strip.empty?

      summary = text[/^\*\*Qué cubre\.?\*\*\s*(.+)$/, 1]&.strip.presence
      goals_block = text[/^\*\*Al terminar[^\n]*\*\*\s*\n(.*?)(?=^\*\*|\z)/m, 1].to_s
      goals = goals_block.lines.filter_map { |line| line[/^\s*[-*]\s+(.+)$/, 1]&.strip.presence }
      points = table_rows(text).filter_map { |row| map_point(row) }
      MapInfo.new(summary:, goals:, points:)
    end

    # "🟡 (se cuela tras は: はも ✗)" → status "yellow", nota "se cuela tras は: はも ✗".
    def map_point(row)
      point = row["punto"].to_s.strip
      return nil if point.empty?

      cell = row.find { |key, _| key.start_with?("estado") }&.last.to_s.strip
      emoji = MAP_STATUSES.keys.min_by { |key| cell.index(key) || cell.length + 1 }
      status = cell.include?(emoji) ? MAP_STATUSES[emoji] : nil
      note = status ? cell.sub(emoji, "").strip : cell
      note = note[1..-2].strip if note.start_with?("(") && note.end_with?(")") && note.count("(") == 1
      MapPointRow.new(point:, level: row["nivel"].presence, status:, note: note.presence)
    end

    # Filas de la primera tabla de un texto, como hashes con los encabezados en minúscula.
    def table_rows(text)
      tables(text).first.to_a
    end

    # Todas las tablas de un texto (líneas seguidas que empiezan con "|").
    def tables(text)
      text.lines.map(&:strip).chunk_while { |a, b| a.start_with?("|") == b.start_with?("|") }
          .select { |lines| lines.first.start_with?("|") && lines.size >= 3 }
          .map do |lines|
            header = cells(lines.first).map(&:downcase)
            lines.drop(2).map { |line| header.zip(cells(line)).to_h }
          end
    end

    def cells(line)
      line.delete_prefix("|").delete_suffix("|").split("|").map(&:strip)
    end

    # §4: una fila puede traer varios kanji ("家 / 族"); las columnas con el mismo número de
    # partes se reparten, y las demás (compuestos, motivo) se comparten. Las filas con listas
    # largas ("一・中・二…", repaso pasivo) no son kanji curados y se saltan.
    def kanji_rows
      table_rows(section(4)).flat_map do |row|
        characters = row["kanji"].to_s.split(%r{\s*/\s*})
        next [] unless characters.all? { |part| part.match?(/\A\p{Han}\z/) }

        characters.each_with_index.map do |character, index|
          part = ->(column) { split_for(row[column], characters.size, index) }
          KanjiRow.new(character:, meaning_es: part.("significado"), on_text: part.("on"), kun_text: part.("kun"),
                       compounds: row["compuestos"].presence, why_now: row["por qué ahora"].presence,
                       priority: part.("prioridad"), jlpt: part.("jlpt"))
        end
      end
    end

    def split_for(value, count, index)
      return value.presence if count == 1 || value.blank?

      parts = value.split(%r{\s+/\s+})
      (parts.size == count ? parts[index] : value).presence
    end

    # §5: la primera columna es el verbo; puede traer variantes ("です / だ").
    def verb_terms
      table_rows(section(5)).flat_map do |row|
        verb = row.values.first.to_s
        note = [ row["grupo"], row["frecuencia"] || row["frec."] ].compact_blank.join(" · ").presence
        split_terms(verb).map { |raw| Term.new(raw:, meaning_es: row["significado"].presence, note:) }
      end
    end

    # §6: el vocabulario útil está en las tablas "Palabra | Uso", o en una lista en la línea
    # de "Alta frecuencia…": "…🔧: スマホ (móvil), パソコン / PC, …".
    def high_frequency_terms
      rows = tables(section(6)).select { |table| table.first&.keys&.first&.start_with?("palabra") }.flatten
      if rows.any?
        rows.flat_map do |row|
          raw, usage = row.values
          terms = split_terms(raw.to_s)
          terms.each_with_index.map do |term, index|
            Term.new(raw: term, meaning_es: split_for(usage, terms.size, index), note: nil)
          end
        end
      else
        block = section(6)[/^\*\*Alta frecuencia.*?(?=^\*\*|\z)/m].to_s
        return [] if block.empty?

        inline = block.lines.first.to_s.split(":", 2).last.to_s.strip.delete_suffix(".")
        top_level_split(inline).flat_map do |item|
          gloss = item[/\(([^)]*)\)\s*\z/, 1]
          split_terms(item.sub(/\s*\([^)]*\)\s*\z/, "")).map { |term| Term.new(raw: term, meaning_es: gloss, note: nil) }
        end
      end
    end

    # "アルバイト / バイト" → dos términos; sin marcas (🔧, ⚠️) ni referencias "(L3)".
    def split_terms(text)
      text.split(%r{\s*[/／]\s*}).map { |term| clean_term(term) }.compact_blank
    end

    def clean_term(term)
      term.gsub(/🔧|⚠️|⚠|\*/, "").gsub(/\s*\((?:L\d+|libro)[^)]*\)/i, "").sub(/[！!？?。]+\z/, "").strip
    end

    # Separa por comas que no están dentro de paréntesis.
    def top_level_split(text)
      depth = 0
      text.each_char.with_object([ +"" ]) do |char, parts|
        depth += 1 if "(（".include?(char)
        depth -= 1 if ")）".include?(char)
        if depth.zero? && "、,".include?(char)
          parts << +""
        else
          parts.last << char
        end
      end.map(&:strip).compact_blank
    end

    # §12: "- [ ] texto", agrupadas bajo el último subtítulo en negrita.
    def checklist_rows
      group = nil
      section(12).lines.filter_map do |line|
        if (title = line[/^\*\*(.+?)\*\*\s*$/, 1])
          group = title.strip.delete_suffix(".")
          nil
        elsif (match = line.match(/^\s*- \[([ xX])\]\s+(.+)$/))
          ChecklistRow.new(group:, text: match[2].strip, checked: match[1] != " ")
        end
      end
    end
  end
end
