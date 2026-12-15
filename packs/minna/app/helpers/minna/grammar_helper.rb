# typed: false

module Minna
  # La gramática de la lección (§2 de la guía) como HTML. Usa la furigana de LessonsHelper.
  # typed: false, como NavigationHelper: Sorbet no conoce tag ni safe_join en un módulo suelto.
  module GrammarHelper
    # Texto de la gramática (§2) en una línea: la furigana como ruby, **x** → <strong> y
    # *x* → <em>. Todo lo demás se escapa, así que la guía no puede colar otro HTML.
    def grammar_inline(text)
      html = furigana(text.to_s) || ""
      html.to_str
          .gsub(/\*\*(.+?)\*\*/, "<strong>\\1</strong>")
          .gsub(/(?<![*\w])\*(?=\S)([^*\n]+?)(?<=\S)\*(?![*\w])/, "<em>\\1</em>")
          .html_safe
    end

    GRAMMAR_TABLE_SEPARATOR = /\A\|?[\s:|-]*-{3,}[\s:|-]*\z/
    GRAMMAR_ORDERED_ITEM = /\A\d+\.\s+/
    GRAMMAR_BULLET_ITEM = /\A[-*]\s+/

    # La gramática (§2) como HTML, a partir de sus bloques (los párrafos de la guía, separados
    # por líneas en blanco). Un renderizador mínimo de Markdown, sin gemas: títulos, tablas,
    # listas y párrafos. Solo genera las etiquetas de aquí; el texto pasa por grammar_inline.
    def grammar_html(blocks)
      safe_join(blocks.map { |block| grammar_block(block) })
    end

    private

    def grammar_block(block)
      lines = block.lines.map(&:rstrip).reject(&:empty?)
      first = lines.first.to_s

      if lines.one? && (heading = first.match(/\A(#+)\s+(.+)\z/))
        grammar_heading(heading[1].to_s.length, heading[2].to_s)
      elsif lines.all? { |line| line.start_with?("|") }
        grammar_table(lines)
      elsif first.match?(GRAMMAR_ORDERED_ITEM)
        grammar_list(:ol, lines, GRAMMAR_ORDERED_ITEM, "list-decimal")
      elsif first.match?(GRAMMAR_BULLET_ITEM)
        grammar_list(:ul, lines, GRAMMAR_BULLET_ITEM, "list-disc")
      else
        tag.p(grammar_inline(lines.join("\n")), class: [ "whitespace-pre-line", furigana_class(block) ])
      end
    end

    # ### es el título de un punto (h3); #### y más, un apartado dentro de él (h4).
    def grammar_heading(level, text)
      if level <= 3
        tag.h3(grammar_inline(text), class: "pt-6 text-lg font-bold text-sumi first:pt-0")
      else
        tag.h4(grammar_inline(text), class: "pt-2 font-bold text-sumi")
      end
    end

    # La primera fila es la cabecera; la de guiones (| --- |) se descarta.
    def grammar_table(lines)
      rows = lines.reject { |line| line.match?(GRAMMAR_TABLE_SEPARATOR) }.map { |line| grammar_cells(line) }
      head, *body = rows
      cell = "border-b border-sumi/10 py-2 pr-4 align-top"

      tag.div(class: "overflow-x-auto") do
        tag.table(class: "w-full border-collapse text-left text-sm") do
          header = tag.thead do
            tag.tr { safe_join(head.to_a.map { |text| tag.th(grammar_inline(text), class: "#{cell} border-sumi/20 font-medium text-nezumi") }) }
          end
          rows_html = tag.tbody do
            safe_join(body.map { |row| tag.tr { safe_join(row.map { |text| tag.td(grammar_inline(text), class: [ cell, furigana_class(text) ]) }) } })
          end
          header + rows_html
        end
      end
    end

    def grammar_cells(line)
      line.strip.delete_prefix("|").delete_suffix("|").split("|").map(&:strip)
    end

    # Cada línea que empieza como ítem abre uno nuevo; las demás continúan el anterior.
    def grammar_list(name, lines, marker, list_class)
      items = lines.each_with_object([]) do |line, acc|
        if line.match?(marker) || acc.empty?
          acc << line.sub(marker, "")
        else
          acc[-1] = "#{acc[-1]}\n#{line.strip}"
        end
      end

      content_tag(name, class: "#{list_class} space-y-1 pl-6") do
        safe_join(items.map { |item| tag.li(grammar_inline(item), class: [ "whitespace-pre-line", furigana_class(item) ]) })
      end
    end

  end
end
