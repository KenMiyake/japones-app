# Por dentro: cómo funciona una app Rails, con esta como ejemplo

Una serie para entender la aplicación de principio a fin: desde que se levanta el proceso
hasta que una request se convierte en HTML en tu pantalla. Cada capítulo explica el mecanismo
general de Rails, lo muestra en esta app y lo conecta con la teoría que lo sustenta, para
poder aplicarlo a cualquier otra app Rails.

## Ruta de lectura

| # | Capítulo | Responde a |
|---|---|---|
| 1 | [El arranque](01-arranque.md) | ¿Qué pasa entre `docker compose up` y «Listening on :3000»? Bundler, Railties, initializers, Zeitwerk, packs, recarga, Puma, hilos y GVL |
| 2 | [De la request a la respuesta](02-request.md) | ¿Qué recorre una request? HTTP, Rack, middleware, router, controlador, sesión, PRG, excepciones |
| 3 | [Los datos](03-datos.md) | ¿Cómo se habla con la base? Active Record, consultas perezosas, N+1, callbacks, transacciones ACID, bloqueos, migraciones |
| 4 | [La vista y el navegador](04-vista-y-navegador.md) | ¿Cómo se hace el HTML y qué hace el navegador con él? ERB, layouts, componentes, escapado, assets, Hotwire |
| 5 | [Arquitectura y teoría](05-arquitectura-y-teoria.md) | ¿Por qué está hecha así? MVC, capas, patrones, modularidad, packs, tipos, tests. Con bibliografía |
| 6 | [Cómo leer cualquier app Rails](06-leer-cualquier-app-rails.md) | ¿Cómo me oriento en otra app? Ruta de lectura, comandos y ejercicios |

## Cómo encaja con el resto de la documentación

```mermaid
flowchart TB
    RB["Ruby y Rails desde cero<br/>docs/ruby-y-rails/<br/>(el lenguaje y sus convenciones)"] --> PD["Esta serie<br/>(el mecanismo, capítulo a capítulo)"]
    PD --> DIA["README → Cómo funciona por dentro<br/>(un día de estudio, request a request)"]
    PD --> FL["Flujo de la aplicación<br/>(Turbo y Stimulus en detalle)"]
    DIA --> PK["README de cada pack → Por dentro<br/>(core, kanji_study, srs, minna)"]
```

- **Antes:** si Ruby o las convenciones de Rails son nuevas, empieza por
  [Ruby y Rails desde cero](../ruby-y-rails/README.md).
- **En paralelo:** la sección [Cómo funciona por dentro](../../README.md#cómo-funciona-por-dentro-un-día-de-estudio)
  del README sigue un día de estudio real, y el [flujo de la aplicación](../flujo-de-la-aplicacion.md)
  detalla Turbo y Stimulus.
- **Después:** el apartado «Por dentro» de cada pack ([`core`](../../packs/core/README.md#por-dentro),
  [`kanji_study`](../../packs/kanji_study/README.md#por-dentro), [`srs`](../../packs/srs/README.md#por-dentro),
  [`minna`](../../packs/minna/README.md#por-dentro)) explica los flujos y las reglas de cada dominio.
