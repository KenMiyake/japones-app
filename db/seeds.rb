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

groups = KanjiStudy::ConfusableGroupSeeder.call
puts "Grupos para distinguir creados: #{groups.created} (ya existían: #{groups.skipped})"
puts "Kanji de referencia creados: #{groups.reference_kanji.join(' ')}" if groups.reference_kanji.any?

# Tarjetas de repaso (pack srs) para los kanji del plan, los sabidos y los grupos en modo tarjeta.
KanjiStudy::CardSync.sync_all
puts "Tarjetas de repaso: #{Srs::Card.count} (#{Srs::Card.group(:state).count.map { |s, n| "#{n} #{s}" }.join(', ')})"
