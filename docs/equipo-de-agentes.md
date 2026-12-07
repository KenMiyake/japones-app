# Equipo de agentes

Cómo se usan los agentes en este proyecto **desde el 3 de diciembre de 2026**. La experiencia
anterior, con muchos agentes en paralelo, y por qué se cambió están en
[`docs/metodologia/`](metodologia/).

## Forma de trabajo

- **Sin multiagente para programar.** Se avanza **concentrados por funcionalidad,** con un solo
  agente que programa (el coordinador) y una ficha decidida antes de empezar.
- **Agentes especializados solo donde aportan una mirada independiente:** las decisiones de diseño
  (sobre todo visual), la investigación en la web y, en cambios de riesgo, la revisión.
- **Ken decide** lo clave: diseño, producto y plataforma. Los agentes proponen y recomiendan, y
  marcan como **[DECISIÓN DE KEN]** lo que le toca a él.

## Agentes

Las definiciones están en [`.claude/agents/`](../.claude/agents/).

| Agente | Cuándo | Modelo | Herramientas |
|---|---|---|---|
| `disenador-visual` (Aiko) | Cualquier decisión o revisión de diseño visual | Sonnet | Solo lectura |
| `disenador-interaccion` (Haruki) | Decisiones grandes de flujo o estructura | Sonnet | Solo lectura |
| `evaluador` | Revisión ciega en cambios de riesgo (migraciones, datos, seguridad) | Sonnet; el grande si el riesgo es alto | Lectura y tests |
| `investigador` | Estado del arte con fuentes | Sonnet | Solo búsqueda web y lectura de páginas (limita el prompt injection) |
| `pedagogo`, `estudiante` | Como lentes dentro de una ficha cuando el cambio toca cómo se aprende | Sonnet | Solo lectura |
| `arquitecto`, `facilitador` | En reserva: el coordinador hace hoy estos papeles | — | — |

## Cómo deciden los diseñadores

Los diseñadores no opinan en el vacío. Trabajan sobre:

1. [`docs/diseno/sistema.md`](diseno/sistema.md): principios, tokens y patrones;
2. [`docs/diseno/decisiones.md`](diseno/decisiones.md): todo lo decidido, con su porqué;
3. [`docs/diseno/fundamentos.md`](diseno/fundamentos.md): el oficio (crítica, principios visuales
   y de interacción, tipografía japonesa, accesibilidad), con fuentes;
4. **capturas reales** de la app, nunca solo el código.

Cada crítica sigue la secuencia objetivo → observación → juicio → propuesta, con una rúbrica por
dimensiones. Las opciones dicen qué decisiones anteriores siguen o rompen. Ken decide y la
decisión se anota en `decisiones.md`. Así las decisiones se acumulan de forma coherente
(«orgánica») en lugar de contradecirse.

## Ciclo de una funcionalidad

1. **Ficha** con el objetivo, el alcance, los criterios y, si hay interfaz, un boceto. Si hay
   decisiones de diseño, pasada de Aiko (y de Haruki si es de flujo) sobre capturas o bocetos.
   Ken decide.
2. **Implementación** por el coordinador, directo en `main` (por ahora; ver
   [PR, CI y directo a main](metodologia/2026-12-06-pr-ci-y-directo-a-main.md)).
3. **Verificación:** tests locales y capturas. Pasada de diseño sobre las capturas si hubo cambio
   visual. Evaluador ciego solo si el cambio es de riesgo.
4. **Push a main** y reconstruir la app de uso (`docker compose up -d --build app`). Lo que quede
   por decidir va en el mensaje a Ken. El CI corre solo tras el push y no se espera.
