namespace :kanji_study do
  desc "Completa kanji y grupos para distinguir con la guía (kanji.txt y metodo.md §5) y db/seeds/confusable_groups_extra.csv. Ruta: kanji_study:import[ruta] o MINNA_GUIDE_DIR (la misma de minna:import)"
  task :import, [ :path ] => :environment do |_task, args|
    # MINNA_GUIDE_DIR se comparte con minna:import: es la raíz de toda la guía.
    path = args[:path].presence || ENV["MINNA_GUIDE_DIR"].presence || "/material-japones"
    result = KanjiStudy::GuideImporter.call(source_dir: path)

    puts "Kanji completados: #{result.kanji_completed}"
    puts "Kanji creados como referencia (sin semana ni tarjetas): #{result.kanji_created.size} #{result.kanji_created.join(' ')}".strip
    puts "Grupos creados: #{result.groups_created.join(' ').presence || 'ninguno'}"
    puts "Kanji de referencia creados: #{result.reference_kanji.join(' ')}" if result.reference_kanji.any?
    puts "Familias ya cubiertas por otro grupo (no se tocan): #{result.groups_covered.join(' ')}" if result.groups_covered.any?
    puts "Grupos que pasan a tarjeta: #{result.groups_to_card.join(' ')}" if result.groups_to_card.any?
    if result.warnings.any?
      puts "Avisos (#{result.warnings.size}):"
      result.warnings.each { |warning| puts "  - #{warning}" }
    end
  end

  # Solo las mnemotecnias: a diferencia de db:seed, no corre CardSync.sync_all ni los demás
  # seeders, así que no toca tarjetas ni kanji.
  desc "Carga las mnemotecnias de db/seeds/mnemonics.csv en los kanji que aún no tienen"
  task mnemonics: :environment do
    result = KanjiStudy::MnemonicSeeder.call
    puts "Mnemotecnias cargadas: #{result.written} (ya tenían, vacías o no existe el kanji: #{result.skipped})"
  end
end
