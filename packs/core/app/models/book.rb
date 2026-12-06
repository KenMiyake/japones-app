# typed: true

# Un libro de lecciones. Hoy solo Minna no Nihongo I (L01–L25); cuando se añadan más
# libros, se suman aquí (o pasan a la base si hace falta editarlos).
Book = Data.define(:name, :lesson_numbers) do
  def lessons
    Lesson.where(number: lesson_numbers).ordered
  end

  def size
    lesson_numbers.size
  end
end

class Book
  MINNA_I = new(name: "Minna no Nihongo I", lesson_numbers: 1..25)
  ALL = [ MINNA_I ].freeze
end
