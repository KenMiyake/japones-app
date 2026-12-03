# Equipo de agentes

El desarrollo se reparte entre agentes con roles distintos que se critican entre sí. Las
definiciones están en `.claude/agents/`.

| Agente | Rol | Puede escribir |
|---|---|---|
| `facilitador` | Product owner: objetivo, rondas y síntesis para Ken | Docs y ADR |
| `disenador-interaccion` | Haruki: flujos, gestos, estados, móvil primero | No |
| `disenador-visual` | Aiko: sistema visual, tipografía japonesa, legibilidad | No |
| `arquitecto` | Ingeniería, patrones con criterio, implementación | Sí |
| `evaluador` | Revisión independiente, sin conocer el razonamiento del autor | No (corre tests) |
| `pedagogo` | ¿Ayuda a aprender? Repetición espaciada, *Minna* | No |
| `estudiante` | Reacciona al flujo como usuario real, en el móvil | No |
| `investigador` | Estado del arte: busca y lee fuentes y entrega un informe con citas. Solo tiene búsqueda web y lectura de páginas, para limitar el prompt injection | No |

## Quién decide

**Ken tiene la última palabra** en las decisiones clave de diseño y de producto:
navegación, identidad visual, flujos principales, plataforma y todo lo que un agente marque
como **[DECISIÓN DE KEN]**. Los agentes proponen y recomiendan; el facilitador prepara la
decisión y la registra como ADR una vez tomada.

## Ciclo de una funcionalidad

1. **Propuesta:** los roles pertinentes proponen en paralelo (no todos opinan siempre).
2. **Crítica:** el evaluador recibe el objetivo y las propuestas, sin la justificación.
   Diseño y pedagogía se critican entre sí; el estudiante recorre el flujo.
3. **Síntesis:** el facilitador presenta opciones y una recomendación a Ken.
4. **Decisión de Ken.**
5. **Implementación:** el arquitecto construye; el evaluador revisa el diff; `bin/ci` en verde.

Como mucho tres rondas por tema. Toda crítica lleva severidad (bloqueante, mejora o detalle)
y una propuesta concreta.

## Quién participa según el tema

| Tema | Participan |
|---|---|
| Pantalla o flujo nuevo | Los dos diseñadores, pedagogo, estudiante, evaluador |
| Contenido o método de estudio | Pedagogo, estudiante |
| Refactor o infraestructura | Arquitecto, evaluador |
| Plataforma (p. ej., móvil) | Todos |
