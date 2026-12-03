# Estado del arte en desarrollo multiagente y propuesta de metodología v2 (3 de diciembre de 2026)

Síntesis de un estudio corto (3 investigadores en paralelo, rol `investigador` con solo búsqueda
web y lectura de páginas, modelo Sonnet, ~66 k tokens en total), aplicado a los problemas
medidos en [los aprendizajes de diciembre](2026-12-aprendizajes-desarrollo-multiagente.md).

**Límites del estudio:**
- Los investigadores trabajaron sobre todo con resúmenes de búsqueda y leyeron pocas páginas
  completas.
- Las cifras marcadas «no verificada» no se comprobaron en la fuente primaria.
- Casi toda la evidencia viene de benchmarks de Python o de los propios autores de cada framework,
  no de apps Rails ni de equipos pequeños.

Es una guía para decidir, no una verdad cerrada.

## 1. Qué dice la evidencia

### Cuándo conviene un sistema multiagente

- **El multiagente rinde porque gasta más tokens en trabajo paralelizable.** Anthropic, en su
  sistema de investigación (Opus como líder y Sonnet como subagentes), mide una mejora del 90 %
  frente a un solo agente, pero con unas 15 veces los tokens de un chat. El uso de tokens explica
  ~80 % de la varianza
  ([Anthropic](https://www.anthropic.com/engineering/multi-agent-research-system)). El propio
  artículo advierte que encaja mal cuando los agentes comparten contexto o hay muchas
  dependencias, y eso es típico de programar.
- **En tareas secuenciales empeora.** Google/MIT, en 180 configuraciones, miden caídas del 39–70 %
  en razonamiento secuencial y mejoras del 81 % en tareas paralelizables con coordinación
  centralizada. Sus benchmarks no son de software
  ([arXiv 2512.08296](https://arxiv.org/abs/2512.08296)).
- **Cognition** ([Don't Build Multi-Agents](https://cognition.com/blog/dont-build-multi-agents)):
  los subagentes en paralelo toman decisiones implícitas que se contradicen. Recomiendan un agente
  lineal con el historial comprimido, y subagentes solo para preguntas acotadas. Es una opinión de
  empresa, no un estudio.
- **Por qué fallan** (MAST, [arXiv 2503.13657](https://arxiv.org/abs/2503.13657), más de 1 600
  trazas de 7 frameworks): por diseño del sistema, por desalineación entre agentes y por falta de
  verificación. Las mejoras frente a un solo agente suelen ser mínimas.
- **Roles «tipo empresa»** (ChatDev, MetaGPT): no superan a métodos simples en tareas reales
  ([arXiv 2505.16975](https://arxiv.org/pdf/2505.16975)). Lo aprovechable de MetaGPT es otra cosa:
  **pasar artefactos estructurados en vez de conversación**.
- **Anthropic, en producción:** guarda el plan en memoria externa, **pasa referencias a archivos en
  vez de texto** («juego del teléfono») y reanuda desde puntos de control. Su recomendación general:
  la solución más simple posible
  ([Building effective agents](https://www.anthropic.com/engineering/building-effective-agents)).

### Memoria y contexto

- **Para código, la búsqueda agéntica (grep, glob, leer archivos) es el estándar; los embeddings
  son, como mucho, un complemento.**
  - Claude Code habría probado RAG con embeddings y lo habría dejado por la búsqueda agéntica.
    Es un relato de segunda mano, no verificado.
  - Un estudio controlado encuentra que grep supera a la recuperación vectorial, aunque en memoria
    conversacional, no en código ([arXiv 2605.15184](https://arxiv.org/abs/2605.15184)).
  - **No hay evidencia sólida de que una base vectorial ayude más que buenas herramientas de
    búsqueda en un repositorio.**
- **Los archivos de contexto (CLAUDE.md, AGENTS.md) ayudan poco y cuestan**
  ([arXiv 2602.11988](https://arxiv.org/abs/2602.11988)):
  - escritos por personas, unos +4 %;
  - generados por un LLM, un efecto ligeramente negativo;
  - en ambos casos, más de un 20 % de coste de inferencia.

  Conviene incluir solo lo que no se deduce del código.
- **Sistemas de memoria** (Mem0, Zep, Letta): están pensados para memoria conversacional de
  usuarios, y sus cifras se contradicen según quién mide. No aplican al conocimiento de un
  proyecto de código.
- **Servidores MCP de memoria sobre pgvector:** existen varios, comunitarios y pequeños, sin
  verificar. Además, un servidor de memoria es otra vía de entrada para prompt injection.
- **Ingeniería de contexto** (Anthropic): recuperar «justo a tiempo», tomar notas fuera del
  contexto y aislar las búsquedas largas en subagentes que devuelven solo un resumen
  ([Effective context engineering](https://anthropic.com/engineering/effective-context-engineering-for-ai-agents)).
- **Subagentes de Claude Code** ([docs](https://code.claude.com/docs/en/sub-agents)): cada uno tiene
  su propio contexto y devuelve solo su resumen. **Reanudarlos con `SendMessage` recarga todo su
  historial**, y eso explica los 130–230 k medidos. Hay un modo experimental, «agent teams», con
  lista de tareas compartida, pero es más caro.

### Roles, revisión y coste

- **El patrón autor-revisor funciona, pero tiene sesgos.**
  - Un juez del mismo modelo tiende a favorecer su propia salida
    ([arXiv 2504.03846](https://arxiv.org/html/2504.03846v3)).
  - Lo mitigan dos cosas: **evaluar sin el razonamiento del autor** y hacerlo por dimensiones de
    forma estructurada, con −31,5 % de sesgo según [arXiv 2604.22891](https://arxiv.org/abs/2604.22891).
  - Nuestro evaluador ciego coincide con esa práctica.
- **Niveles de modelo:** un modelo grande lidera y modelos medianos trabajan; es el patrón de
  Anthropic. RouteLLM ahorra más de 2× con ~90 % de la calidad, aunque en chat, no en código. Más
  gasto no implica proporcionalmente más tareas resueltas.
- **Coste en Claude Code**
  ([Manage costs](https://code.claude.com/docs/en/costs.md)):
  - caché de prompts automática: la lectura cuesta ~0,1× la entrada (no verificado);
  - compactación automática;
  - `/usage` para ver la tasa de aciertos de la caché.
- **Métrica estándar:** **coste por tarea resuelta**, es decir, el gasto total entre las
  incidencias resueltas ([SWE-Bench+](https://arxiv.org/pdf/2410.06992)).
- **Persona en el bucle:** el desarrollo guiado por especificación (GitHub Spec Kit) va de la
  especificación al plan, luego a las tareas y al código, con puntos de control humanos
  ([GitHub](https://github.blog/ai-ml/spec-driven-development-with-ai-get-started-with-a-new-open-source-toolkit/)).
  La evidencia es de practicantes, no experimental
  ([Thoughtworks Radar](https://www.thoughtworks.com/radar/languages-and-frameworks/github-spec-kit)).

## 2. Qué significa para este proyecto

Nuestros tres costes principales son exactamente los que describen las fuentes:

| Problema medido | Lo que dicen las fuentes | Remedio |
|---|---|---|
| Agentes reanudados de 130–230 k | `SendMessage` recarga el historial completo | Agente nuevo con un **relevo escrito** (ficha + diff + hallazgos), en vez de reanudar |
| Arranque en frío de 20–40 k por agente | Recuperar justo a tiempo; archivos de contexto cortos y escritos por personas | Un **CLAUDE.md breve y curado a mano** y prompts de arranque mínimos con rutas |
| Retrabajo por decisiones tardías | Decisiones implícitas que se contradicen (Cognition); especificación antes que código | **Ficha aprobada antes de programar,** con contratos y decisiones ya respondidas |
| Coordinador como cuello de botella | Pasar referencias a archivos, no texto; estado explícito | **Estado en archivos** (fichas, hallazgos) y el coordinador pasa rutas |
| 5 desarrolladores en paralelo, con conflictos | El multiagente empeora con dependencias; paralelizar solo lo disjunto | **Como mucho 2–3 en paralelo,** y solo con archivos y decisiones disjuntos |

**Qué no hacer todavía:**
- base vectorial del código;
- Mem0, Zep o Letta;
- un servidor MCP de memoria;
- adoptar LangGraph o CrewAI.

No hay evidencia de beneficio para este tamaño, añaden mantenimiento y una vía de entrada para
inyección, y los subagentes de Claude Code con archivos de estado cubren el caso. **pgvector solo
se reconsideraría** si las notas de aprendizaje dejan de caber en archivos con un índice.

## 3. Propuesta: metodología v2

1. **Un solo agente por defecto.** El coordinador hace el trabajo secuencial o de contexto
   compartido. Se lanzan subagentes solo para:
   - (a) revisión independiente;
   - (b) búsquedas o investigaciones acotadas que devuelven un resumen;
   - (c) como mucho 2–3 funcionalidades en paralelo con archivos y decisiones disjuntos.
2. **Ficha antes de programar** (`docs/fichas/NNNN-nombre.md`): alcance, criterios de aceptación,
   boceto si hay interfaz, contratos con otras partes y **decisiones de Ken ya respondidas**. Ken la
   aprueba y entonces se programa. Los PRs solo verifican.
3. **Estado en archivos, no en la conversación:**
   - la ficha es el contrato;
   - los hallazgos del evaluador y del diseño se escriben en el PR o en un archivo de la rama;
   - el coordinador pasa rutas, no reenvía texto.
4. **Nada de reanudar agentes largos:** cada ronda de correcciones la hace un agente nuevo que
   recibe la ficha, el diff y los hallazgos. O la hace el coordinador, si es pequeña.
5. **Roles reducidos:**
   - **desarrollador** (el coordinador o un subagente);
   - **evaluador ciego**, en Sonnet por defecto y en el modelo grande para migraciones, seguridad
     o datos;
   - **una sola pasada de diseño** sobre capturas, que reúne interacción y visual;
   - **pedagogía y estudiante** como lentes dentro de la ficha cuando haga falta, no como agentes
     fijos;
   - **investigador**, solo con web, para el estado del arte;
   - **Ken decide.**
6. **Memoria barata primero:**
   - un CLAUDE.md corto escrito a mano: comandos, convenciones, trampas conocidas y enlaces a los
     ADR;
   - notas de aprendizaje versionadas en el repo;
   - la memoria del usuario para preferencias.
7. **CI como verificador determinista antes del juicio de un LLM:** tests de sistema de los flujos
   clave y capturas automáticas, para que la revisión de diseño no necesite servidores por agente.
8. **Métricas por PR:**
   - tokens (`/cost` y `/usage`);
   - hallazgos del evaluador confirmados o descartados;
   - commits de retrabajo tras decisiones tardías;
   - tasa de aciertos de la caché;
   - tiempo hasta el merge.

## 4. Piloto propuesto

Aplicar la v2 a lo siguiente del plan: **la ficha del ADR 0009 y su implementación.**

- **Antes de empezar,** dos experimentos baratos:
  - correr el evaluador en Sonnet y en el modelo grande sobre 2–3 ramas ya revisadas, para ver si
    el mediano encuentra lo mismo;
  - escribir el CLAUDE.md corto.
- **Al terminar,** comparar con la iteración «Escritorio 1» (~835 k tokens en 3 ramas y 2–3 rondas
  por rama) en las métricas del punto 8.

## 5. Decisión de Ken (3 de diciembre de 2026)

- **Por ahora no se trabaja en multiagente.** Se avanza **concentrados por funcionalidad,** con un
  solo agente que programa. Coincide con la evidencia: en código, que es secuencial y comparte
  contexto, un agente con buen contexto rinde igual o mejor y cuesta mucho menos.
- **Agentes especializados solo para las decisiones de diseño, sobre todo de diseño visual,**
  construidos para que las decisiones sean lo más **orgánicas** posible: que salgan de principios
  y de un historial de decisiones coherente, no de opiniones sueltas en cada PR. El cómo se define
  aparte (sistema de diseño vivo como memoria, capturas reales, rúbrica por dimensiones e
  independencia del que programa).
- La ficha antes de programar, el evaluador ciego en Sonnet en los cambios de riesgo y el
  CLAUDE.md corto siguen como propuesta.
