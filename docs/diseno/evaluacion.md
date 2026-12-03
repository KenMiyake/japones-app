# Cómo se evalúa a los agentes de diseño

La crítica de diseño se mide como el código: con pruebas repetibles, métricas y comparación con
alternativas. Así se sabe si la metodología (sistema vivo, decisiones y fundamentos, más una
rúbrica) rinde más que otras.

## Variantes a comparar (sobre las mismas capturas)

| Variante | Qué es |
|---|---|
| A | Sin diseñador: solo el coordinador, al programar |
| B | Una petición genérica: «revisa esta interfaz» |
| C | Personaje sin sistema (la definición antigua de Aiko) |
| D | **Metodología actual:** personaje con sistema, decisiones, fundamentos y rúbrica |
| E | Referencia: una evaluación heurística clásica (Nielsen) o un diseñador humano |

## Métricas

- **Cobertura:** de una lista de problemas conocidos, escrita antes de ver la respuesta, cuántos
  detecta.
- **Precisión:** de sus hallazgos, cuántos son válidos y útiles. Ken marca cada uno con ✅, ➖ o ❌.
- **Hallazgos nuevos válidos:** los que la lista de referencia no tenía.
- **Coherencia:** propuestas que contradicen `decisiones.md` sin decirlo. El objetivo es 0.
- **Accionabilidad:** hallazgos con una propuesta concreta y con valores.
- **Retrabajo posterior:** decisiones tomadas con su ayuda que después hubo que deshacer. Es el
  indicador más importante a largo plazo.
- **Estabilidad:** si se repite la misma crítica, ¿encuentra lo mismo?
- **Coste:** tokens por crítica.

## Reglas

- La lista de referencia se escribe **antes** de ver la respuesta, para no ajustarla después.
- **Prueba ciega cuando haya que elegir metodología:** Ken compara críticas sin saber de qué
  variante viene cada una, para que no lo convenza el personaje en lugar del contenido.
- Cada calibración se guarda en [`calibraciones/`](calibraciones/).
