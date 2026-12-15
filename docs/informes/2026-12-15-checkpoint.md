# Checkpoint: en qué quedamos (15 de diciembre de 2026)

Punto de partida para la próxima sesión, sea de Ken o de un agente. Todo se escribió sin poder
ejecutar Ruby, Docker ni `gh`: **nada de lo de abajo se ha probado.**

## En main

- Recorrido de primer uso ([ficha 0010](../fichas/0010-recorrido-de-primer-uso.md)). Sin
  tarjetas, su botón final lleva a la lección y arranca la guía de la lección (marca
  `tutorial:handoff` en `tour_controller.js`).
- README como índice. Documentación nueva:
  - [Ruby y Rails desde cero](../ruby-y-rails/README.md);
  - [Por dentro](../por-dentro/README.md);
  - una sección «Por dentro» en el README de cada pack;
  - el [flujo de la aplicación](../flujo-de-la-aplicacion.md) al día.
- `hello_controller.js` borrado y el [backlog](../backlog.md) al día.

## En la rama `feat/lecciones-mapa-y-gramatica`

La rama tiene 14 commits. No está mergeada ni tiene PR, y Ken no quiere que se mergee sin él.
- Pestaña **Mapa** (§1): el estado 🟢🟡🔴 de cada punto se cambia con un clic.
- Pestaña **Gramática** (§2).
- La ruta por defecto de la guía en `docker-compose.yml`, corregida.

El detalle, las decisiones y la descripción del PR están en
[el informe de la rama](https://github.com/KenMiyake/japones-app/blob/feat/lecciones-mapa-y-gramatica/docs/informes/2026-12-15-mapa-y-gramatica-de-la-leccion.md).

## Qué hacer primero

1. Mirar el CI de main en GitHub Actions.
2. En la rama:
   - correr `bin/rails db:migrate` y `bin/rails test`;
   - correr `bin/tapioca dsl Minna::GrammarSection Minna::MapSection Minna::MapPoint` y pasar
     esos modelos a `typed: true`;
   - correr `bin/rails minna:import`.
3. Hacer capturas, a 1440 px y en el móvil, del recorrido de primer uso y de las pestañas Mapa
   y Gramática, para que Aiko las revise.
4. Que Ken decida el orden de las pestañas. Hoy Mapa y Gramática van al final; en la guía son
   la §1 y la §2.

Después, en el [backlog](../backlog.md):
- 6b: los ejemplos del §2 como tarjetas;
- las fichas de las ideas §9, §10 y §12.

## Datos útiles

- La guía de Minna (Material-Japones) está en `C:\Users\Ken Miyake\Desktop\repo-estudio-japones\Material-Japones`.
- Commits semánticos: prefijo convencional y un commit por cambio con sentido propio.
- Ken decide lo clave ([equipo de agentes](../equipo-de-agentes.md)).
