namespace :kanji_study do
  # Solo las mnemotecnias: a diferencia de db:seed, no corre CardSync.sync_all ni los demás
  # seeders, así que no toca tarjetas ni kanji.
  desc "Carga las mnemotecnias de db/seeds/mnemonics.csv en los kanji que aún no tienen"
  task mnemonics: :environment do
    result = KanjiStudy::MnemonicSeeder.call
    puts "Mnemotecnias cargadas: #{result.written} (ya tenían, vacías o no existe el kanji: #{result.skipped})"
  end
end
