# 0007. Tipos con Sorbet y CI en GitHub Actions

- **Estado:** aceptada
- **Fecha:** 2026-11-29

## Contexto

El proyecto tenía `bin/ci` (el CI local que trae Rails 8.1): RuboCop, bundler-audit,
`importmap audit`, Brakeman, tests y seeds. Pero solo corría si alguien se acordaba de
ejecutarlo, y no había chequeo de tipos.

Al revisarlo apareció lo que pasa sin CI automático: `bin/brakeman` llevaba un tiempo
fallando (exige la última versión de Brakeman) sin que nadie lo notara, y al actualizarlo
detectó una vulnerabilidad crítica en Ruby 4.0.9 (CVE-2026-132825), que se corrigió
pasando a 4.0.10.

## Decisión

### GitHub Actions

`.github/workflows/ci.yml` corre en cada push a `main` y en cada pull request lo mismo que
`bin/ci`, en cuatro trabajos paralelos: seguridad, estilo, tipos y tests (con PostgreSQL,
seeds y RBI de Rails al día). `bin/ci` sigue siendo la forma de correrlo todo en local.

### Sorbet, de forma gradual

Sorbet con Tapioca, que genera los RBI (las firmas) de las gemas y de lo que Rails define
en tiempo de ejecución (columnas, asociaciones, rutas) en `sorbet/rbi/`.

- Cada archivo Ruby lleva su nivel (`# typed:`). Se subieron a `true` todos los que pasan
  sin errores (96); el resto queda en `false`, sobre todo tests y helpers.
- No se agregan firmas (`sig`) por ahora: se irán poniendo donde aporten, empezando por
  los servicios.
- El CI falla si Sorbet da errores o si los RBI de Rails quedaron desactualizados.

Alternativas descartadas: RBS + Steep (menos integración con Rails) y no tipar (Sorbet en
modo gradual cuesta poco y atrapa llamadas a métodos que no existen).

## Consecuencias

- Al cambiar modelos o rutas hay que correr `bin/tapioca dsl`; al cambiar gemas,
  `bin/tapioca gem`. El CI avisa si se olvida.
- `sorbet/rbi/` ocupa unos 12 MB, todo generado.
- Tapioca obliga a usar `prism` 1.x (no 2.x) por ahora.
- Spoom no encuentra `srb` cuando lo lanza por su cuenta; `bin/sorbet-bump` le pasa la
  ruta del binario.
- Detalle del día a día: sección "Calidad y CI" de [Desarrollo](../desarrollo.md#calidad-y-ci).
