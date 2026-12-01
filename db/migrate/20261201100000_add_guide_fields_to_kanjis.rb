# typed: true

class AddGuideFieldsToKanjis < ActiveRecord::Migration[8.1]
  def change
    # Campos de la ficha del kanji en la guía (kanji/anki/kanji.txt). Ver ADR 0003.
    change_table :kanjis, bulk: true do |t|
      t.string :keyword              # clave: una palabra que no se repite entre kanji
      t.string :anchor_word          # palabra ancla: 休み
      t.string :anchor_reading       # su lectura: やすみ
      t.text :example_sentence       # 日曜日はうちで休みます。
      t.text :example_cloze          # la misma frase con ＿ en lugar del kanji
      t.text :example_translation
    end
  end
end
