# typed: true

# Gramática de la lección (§2 de la guía): un texto en Markdown, con sus ejemplos numerados.
# Backlog 6a.
class CreateMinnaGrammarSections < ActiveRecord::Migration[8.1]
  def change
    create_table :minna_grammar_sections do |t|
      t.text :body
      t.timestamps
    end
  end
end
