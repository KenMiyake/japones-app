namespace :minna do
  desc "Importa las lecciones de la guía (Material-Japones). Ruta: minna:import[ruta] o MINNA_GUIDE_DIR"
  task :import, [ :path ] => :environment do |_task, args|
    path = args[:path].presence || ENV["MINNA_GUIDE_DIR"].presence || "/material-japones"
    result = Minna::Importer.call(source_dir: path)

    puts "Lecciones: #{result.lessons.join(' ')}"
    puts "Entradas creadas: #{result.entries_created}"
    puts "Palabras creadas en kanji_study: #{result.words_created}"
    puts "Kanji completados en kanji_study: #{result.kanji_completed}"
    puts "Tarjetas de vocabulario creadas: #{result.word_cards_created}"
    if result.warnings.any?
      puts "Avisos (#{result.warnings.size}):"
      result.warnings.each { |warning| puts "  - #{warning}" }
    end
  end
end
