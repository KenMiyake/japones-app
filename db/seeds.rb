# typed: true

# Datos iniciales: bin/rails db:seed
# Cada seeder es idempotente y no sobrescribe lo que ya existe (se puede volver a correr).

plan = PlanSeeder.call
puts "Lecciones creadas: #{plan.lessons_created}"
puts "Semanas del plan creadas: #{plan.weeks_created}"

kanji = KanjiStudy::PlanKanjiSeeder.call
puts "Kanji creados: #{kanji.created} (ya existían: #{kanji.skipped})"

notes = KanjiStudy::MnemonicSeeder.call
puts "Mnemotecnias cargadas: #{notes.written} (ya tenían o no existe el kanji: #{notes.skipped})"

# Los grupos para distinguir, la clave y la frase de ejemplo de cada kanji salen de la guía
# (repo Material-Japones): bin/rails minna:import kanji_study:import

# Tarjetas de repaso (pack srs) para los kanji del plan, los sabidos y los grupos en modo tarjeta.
KanjiStudy::CardSync.sync_all
puts "Tarjetas de repaso: #{Srs::Card.count} (#{Srs::Card.group(:state).count.map { |s, n| "#{n} #{s}" }.join(', ')})"
