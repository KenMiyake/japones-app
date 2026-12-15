# Ruby y Rails desde cero

Un curso para aprender Ruby y Rails en orden, con el código de esta app como ejemplo. Está
pensado para leerse de principio a fin: cada capítulo usa solo lo que explicaron los
anteriores, y termina con ejercicios.

## Por qué este orden

Rails parece mágico (`has_many :reviews` crea métodos, `resources :kanjis` crea siete rutas,
una clase aparece sin `require`) hasta que se conoce el Ruby que hay debajo. Por eso el curso
empieza por el lenguaje y llega a Rails cuando ya se puede leer esa «magia» como código
normal:

```mermaid
flowchart LR
    subgraph "Parte I: Ruby"
        R1["1. Objetos y valores"] --> R2["2. Colecciones y bloques"] --> R3["3. Métodos"] --> R4["4. Clases y módulos"] --> R5["5. Ruby idiomático<br/>y metaprogramación"]
    end
    subgraph "Parte II: Rails"
        S1["6. La filosofía y las<br/>convenciones de Rails"] --> S2["7. Modelos:<br/>Active Record"] --> S3["8. Rutas, controladores<br/>y vistas"] --> S4["9. Tests, tareas<br/>y herramientas"]
    end
    R5 --> S1
```

| # | Capítulo | Al terminar sabrás… |
|---|---|---|
| | **Parte I: Ruby** | |
| 1 | [Objetos y valores](01-objetos-y-valores.md) | Usar la consola, y los tipos básicos: números, textos, símbolos, `nil` y qué es «verdadero» |
| 2 | [Colecciones y bloques](02-colecciones-y-bloques.md) | Arrays, hashes y rangos; qué es un bloque; `each`, `map`, `select`, `reduce` |
| 3 | [Métodos](03-metodos.md) | Definir métodos con argumentos posicionales y con nombre; las convenciones `?`, `!` y `=`; el retorno implícito |
| 4 | [Clases y módulos](04-clases-y-modulos.md) | Clases, herencia, módulos como espacio de nombres y como *mixin*, `self` y la búsqueda de métodos |
| 5 | [Ruby idiomático y metaprogramación](05-ruby-idiomatico-y-meta.md) | *Duck typing*, excepciones, *pattern matching*, y cómo se hacen los DSL que usa Rails |
| | **Parte II: Rails** | |
| 6 | [La filosofía y las convenciones de Rails](06-convenciones-de-rails.md) | Dónde va cada cosa y cómo se llama; generadores, consola y entornos |
| 7 | [Modelos: Active Record](07-modelos.md) | Migraciones, consultas, asociaciones, validaciones, callbacks y Active Support |
| 8 | [Rutas, controladores y vistas](08-rutas-controladores-vistas.md) | Rutas REST, acciones, `params`, formularios, partials, helpers y componentes |
| 9 | [Tests, tareas y herramientas](09-tests-y-herramientas.md) | Minitest, fixtures, tareas de Rake, depurar y leer el log |

## Cómo practicar

Todos los ejemplos se pueden probar en la consola. `irb` es Ruby solo; `rails console` es Ruby
con la app cargada:

```sh
docker compose run --rm web irb                 # Ruby solo
docker compose run --rm web bin/rails console   # Ruby + la app (modelos, servicios…)
```

## Después de este curso

La serie [Por dentro](../por-dentro/README.md) explica cómo funciona la app en
ejecución: el arranque, el camino de una request, los datos, la vista y la teoría de
arquitectura. Este curso enseña a **leer y escribir** el código. Aquella serie enseña cómo
**se mueve**.

## Referencias

- *The Ruby Programming Language*, Flanagan y Matsumoto (O'Reilly, 2008): la referencia
  clásica, coescrita por el autor del lenguaje.
- *Eloquent Ruby*, Russ Olsen (Addison-Wesley, 2011): cómo se escribe Ruby idiomático.
- *Metaprogramming Ruby 2*, Paolo Perrotta (Pragmatic, 2014): la base de los DSL de Rails.
- Documentación oficial: [ruby-doc.org](https://ruby-doc.org) y las
  [guías de Rails](https://guides.rubyonrails.org).
- *The Rails Doctrine*, David Heinemeier Hansson ([rubyonrails.org/doctrine](https://rubyonrails.org/doctrine)).
