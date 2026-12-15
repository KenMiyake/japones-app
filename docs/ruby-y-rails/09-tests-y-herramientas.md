# 9. Tests, tareas y herramientas

## 9.1 Minitest: la forma de un test

Rails trae **Minitest**. Un test es una clase con métodos que empiezan por `test`:

```ruby
# packs/srs/test/services/srs/scheduler_test.rb (simplificado)
require "test_helper"

module Srs
  class SchedulerTest < ActiveSupport::TestCase
    setup do                                   # antes de cada test
      @card = Card.create!(reviewable: lessons(:l01), card_type: "read", due_at: Time.current)
    end

    test "responder Bien saca la tarjeta de nueva y guarda el repaso" do
      Scheduler.new.review!(@card, :good)

      assert_equal "learning", @card.reload.state
      assert_equal 1, @card.reviews.count
    end

    test "una respuesta desconocida lanza un error" do
      assert_raises(ArgumentError) { Scheduler.new.review!(@card, :quizas) }
    end
  end
end
```

| Aserción | Comprueba |
|---|---|
| `assert x` / `refute x` | Que `x` sea verdadero o falso |
| `assert_equal esperado, real` | Igualdad (el esperado va **primero**) |
| `assert_nil x`, `assert_includes lista, x`, `assert_match /re/, texto` | — |
| `assert_raises(Error) { … }` | Que el bloque lance esa excepción |
| `assert_difference "Card.count", 2 do … end` | Que el bloque cambie el número en 2 |
| `assert_changes -> { card.state }, to: "review" do … end` | Que el bloque cambie el valor |

**Cada test corre dentro de una transacción que se deshace al terminar.** Así los tests no se
ensucian entre ellos y pueden correr en cualquier orden.

Fíjate en `reviewable: lessons(:l01)`: los tests de `srs` usan una **lección** como «cosa que
se repasa», y no un kanji. Como la asociación es polimórfica, cualquier modelo vale. Así los
tests de `srs` no dependen de `kanji_study`, igual que su código.

## 9.2 Tipos de test en Rails

| Clase base | Qué prueba | En esta app |
|---|---|---|
| `ActiveSupport::TestCase` | Modelos y servicios | `scheduler_test.rb`, `lesson_progress_test.rb` |
| `ActionDispatch::IntegrationTest` | Requests completas: rutas, controlador y vista | `tutorial_test.rb`, los `*_controller_test.rb` |
| `ViewComponent::TestCase` | Un componente renderizado | `review_card_component_test.rb` |
| `ActionDispatch::SystemTestCase` | Un navegador real (clics, JS) | No se usan |

```ruby
class TutorialTest < ActionDispatch::IntegrationTest
  test "el general arranca solo en el inicio" do
    get root_path                                        # una request de verdad
    assert_response :success
    assert_select "body[data-tour-autostart-value=general]"   # un selector CSS sobre el HTML
  end
end
```

## 9.3 Fixtures: datos de prueba

```yaml
# packs/core/test/fixtures/plan_weeks.yml
s1:
  code: S1
  position: 1
  starts_on: 2026-11-16
  first_lesson: 1
  last_lesson: 3
```

Se cargan una vez antes de los tests y se usan por nombre: `plan_weeks(:s1)`. **En esta app**
cada pack tiene los suyos (`packs/*/test/fixtures/`), y los modelos con namespace declaran su
clase (`_fixture: model_class: KanjiStudy::Kanji`).

## 9.4 El tiempo en los tests

```ruby
travel_to Date.new(2026, 11, 18) do        # congela el reloj
  get root_path
end

Srs::ReviewQueue.new(now: Time.zone.parse("2026-12-15 10:00"))   # o pásalo como argumento
```

Que los servicios reciban `now:` (capítulo 3) es lo que los hace fáciles de probar.

## 9.5 Correr los tests

```sh
docker compose run --rm web bin/rails test                                   # todos
docker compose run --rm web bin/rails test packs/srs                         # un pack
docker compose run --rm web bin/rails test test/integration/tutorial_test.rb:87   # el test de esa línea
docker compose run --rm web bin/ci                                           # todo lo del CI
```

## 9.6 Tareas de Rake

**Rake** es el «make» de Ruby: tareas con nombre, que se pueden encadenar.

```ruby
# packs/minna/lib/tasks/minna.rake (simplificado)
namespace :minna do
  desc "Importa las lecciones de la guía"
  task :import, [:dir] => :environment do |_t, args|     # :environment carga la app
    result = Minna::Importer.call(source_dir: args[:dir] || ENV.fetch("MINNA_GUIDE_DIR", "/material-japones"))
    puts "Lecciones: #{result.lessons.join(', ')}"
  end
end
```

```sh
bin/rails minna:import kanji_study:import     # dos tareas seguidas
bin/rails -T minna                            # las tareas y su descripción
```

La tarea es fina: **la lógica vive en un servicio** (`Minna::Importer`), que se prueba sin
Rake.

## 9.7 Depurar

| Herramienta | Uso |
|---|---|
| `debugger` (gema `debug`) | Pon `debugger` en el código: la ejecución se para ahí y puedes inspeccionar. Con `bin/dev` se conecta en remoto (`RUBY_DEBUG_OPEN`) |
| `Rails.logger.debug x` | Escribe en el log |
| `p x` en un test | Lo más rápido |
| `bin/rails console` | Probar modelos y servicios a mano |
| El log de desarrollo | Cada request con sus parámetros, sus consultas y su tiempo ([Por dentro, 6.2](../por-dentro/06-leer-cualquier-app-rails.md#62-seguir-una-request-concreta)) |
| `objeto.method(:x).source_location` | Dónde está definido un método |

## 9.8 La calidad automática

| Herramienta | Qué revisa | Comando |
|---|---|---|
| **RuboCop** | Estilo y errores comunes | `bin/rubocop` (`-a` corrige lo seguro) |
| **Sorbet** | Tipos (capítulo 5) | `bundle exec srb tc` |
| **Tapioca** | Genera los tipos de lo que crea Rails | `bin/tapioca dsl` tras cambiar modelos o rutas |
| **Brakeman** | Vulnerabilidades en el código Rails | `bin/brakeman` |
| **bundler-audit** | Gemas con vulnerabilidades conocidas | `bin/bundler-audit` |

Todo eso lo corre `bin/ci`, y GitHub Actions lo repite en cada push a `main`
([desarrollo](../desarrollo.md#calidad-y-ci)).

## 9.9 Y ahora

Con este curso ya puedes leer y escribir el código. Para ver cómo se mueve todo en ejecución,
sigue con la serie [Por dentro](../por-dentro/README.md): el arranque, las requests, los datos,
la vista y la arquitectura. Después, el apartado «Por dentro» de cada pack.

## Ejercicios

1. Corre los tests de `packs/srs` y lee `scheduler_test.rb`. ¿Qué comportamientos de FSRS
   protege?
2. Escribe un test para `Minna::LessonProgress` que compruebe que una lección sin contenido
   solo está hecha si se marca a mano.
3. Pon un `debugger` en `Srs::ReviewsController#show`, abre `/review` y examina `@card`.
4. Crea una tarea `bin/rails srs:resumen` que imprima cuántas tarjetas hay en cada estado.
