# typed: false

# Paso de una sola vez (backlog §3): 貸/借 pasa de papel a tarjeta porque la L07 ya está
# escrita en la guía. La importación (kanji_study:import) ya no sube grupos en papel, para no
# pisar esa decisión. Idempotente: solo cambia el grupo si existe y sigue en papel; al
# guardarlo, KanjiStudy::CardSync le crea su tarjeta Distinguir.
class PromoteKasuKariruGroupToCard < ActiveRecord::Migration[8.1]
  def up
    group = KanjiStudy::ConfusableGroup.practice_paper.includes(:kanjis)
                                       .find { |candidate| candidate.kanjis.map(&:character).sort == %w[借 貸].sort }
    group&.update!(practice_mode: :card)
  end

  def down
    # Sin vuelta atrás automática: el modo se cambia en la app (区別 Distinguir).
  end
end
