# 0006. Componentes de UI con ViewComponent

- **Estado:** aceptada
- **Fecha:** 2026-11-29

## Contexto

La interfaz reutilizable estaba repartida en tres sitios: helpers que devuelven HTML
(`badge`), helpers que devuelven listas de clases (`ui_button_class`, `ui_input_class`) y
dos parciales en `app/views/shared/`. Además, el mismo HTML se repetía a mano en muchas
vistas: el encabezado de página (17 veces), el título de sección (9), el estado vacío (8).

Viene una pieza más compleja, el componente de repaso (revelar, valorar, deshacer), que se
usará en la pantalla de repaso y dentro de cada lección del pack `minna`. Conviene tener un
lugar y una forma de hacer componentes antes de construirla.

## Opciones consideradas

### 1. Parciales con *strict locals*

Parciales en `app/views/components/` con sus locales declarados (`<%# locals: (…) -%>`).

- ✅ Sin dependencias; ya se usaba en `_form_errors`.
- ❌ La lógica (tonos, validación de argumentos, cuándo no mostrar nada) termina en helpers.
- ❌ No se pueden probar aislados de una vista.

### 2. ViewComponent ← elegida

Cada componente es una clase Ruby con sus argumentos y su plantilla al lado.

- ✅ Argumentos explícitos, lógica en la clase (`render?`, valores por defecto, errores).
- ✅ Tests aislados y rápidos (`render_inline` + `assert_selector`).
- ✅ Es el estándar en Rails (lo creó GitHub) y convive con parciales y helpers.
- ❌ Una gema más.

### 3. Phlex

Componentes escritos solo en Ruby, sin ERB.

- ✅ Muy rápido y fácil de componer.
- ❌ Cambia el estilo de todas las vistas y es menos conocido.

## Decisión

ViewComponent, con los componentes de interfaz en `app/components/ui/` (`Ui::…Component`)
y una base común `ApplicationComponent`. El primer lote sale de lo que más se repetía:
encabezado de página, título de sección, badge, estado vacío, errores de formulario y
enlace "volver". Se reemplazaron sus 41 copias y los dos parciales de `shared/`.

Se mantienen como helpers:

- `badge`, como atajo que renderiza `Ui::BadgeComponent`.
- `ui_button_class` y `ui_input_class`, porque se aplican a los helpers de Rails
  (`link_to`, `button_to`, `f.text_field`) y un componente no aporta nada ahí.

## Consecuencias

- Cambiar el aspecto de un elemento común (por ejemplo, los títulos de sección en
  mayúsculas espaciadas) se hace en un solo archivo.
- Un componente que solo usa un pack puede vivir en `packs/<pack>/app/components/`.
- El componente de repaso será un ViewComponent.
- Cómo crear uno: [`app/components/README.md`](../../app/components/README.md).
