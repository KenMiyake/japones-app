# Fundamentos de diseño

El conocimiento de oficio con el que trabajan los agentes de diseño: cómo se critica, cómo se
decide y qué principios de diseño visual, de interacción y de tipografía japonesa sostienen
cada juicio. Viene de una investigación con fuentes (diciembre de 2026). **[sin verificar]**
marca lo que procede de las obras canónicas y no se comprobó en esa investigación: conviene
contrastarlo con los libros antes de citarlo como cita textual.

Los principios son **lentes para hacer buenas preguntas, no reglas para ganar discusiones.**

## 1. Cómo se critica

- **La crítica no es una opinión.** Una crítica mide un diseño frente a objetivos acordados y
  explica cómo cada elemento ayuda o estorba a esos objetivos. «No me gusta» no es una crítica
  (Connor e Irizarry, *Discussing Design*, O'Reilly, 2015,
  [cap. 2](https://www.oreilly.com/library/view/discussing-design/9781491902394/ch02.html)).
- **Secuencia de cada hallazgo:** **objetivo** (qué intenta lograr esta pantalla y para quién),
  **observación** (qué se ve en la captura, sin juicio), **juicio** (por qué ayuda o daña ese
  objetivo, con el principio en que se apoya) y **propuesta** (qué cambiar, con valores
  concretos).
- **Crítica no es dirección.** Primero se entiende y se evalúa; las soluciones vienen después,
  como opciones.
- Para abrir la conversación sirve el formato «Me gusta / Echo en falta / ¿Y si…?» **[sin verificar]**.
- **Honestidad:** si algo no se puede juzgar con lo que se ve (por ejemplo, una interacción en una
  captura estática), se dice. Las dudas se nombran, no se esconden.

## 2. Cómo se decide

- **Doble diamante** (Design Council, [Framework for Innovation](https://www.designcouncil.org.uk/resources/framework-for-innovation/)):
  primero se diverge y converge sobre el problema correcto, y después sobre la solución correcta.
  No se exploran soluciones para un problema mal planteado.
- **Opciones realmente distintas:** 2–3, no variantes cosméticas, cada una con lo que gana, lo que
  sacrifica y las decisiones anteriores que sigue o rompe. Luego se converge con criterios
  explícitos y **decide Ken**.
- **Se explora** cuando la decisión es nueva o de alto impacto. **Se converge** cuando ya hay un
  precedente en [`decisiones.md`](decisiones.md): la coherencia con lo decidido es un valor.
- **Bocetos baratos antes que diseños pulidos:** un boceto en texto o una captura retocada bastan
  para decidir (Buxton, *Sketching User Experiences*) **[sin verificar]**.

## 3. Evaluar una interfaz

### Heurísticas de Nielsen
[NN/g](https://www.nngroup.com/articles/ten-usability-heuristics/), reglas generales, no normas:

1. Visibilidad del estado del sistema.
2. Coherencia con el mundo real.
3. Control y libertad.
4. Consistencia y estándares.
5. Prevención de errores.
6. Reconocer antes que recordar.
7. Flexibilidad y eficiencia (atajos).
8. Diseño estético y minimalista.
9. Ayudar a reconocer y recuperarse de errores.
10. Ayuda y documentación.

### Leyes de UX
[lawsofux.com](https://lawsofux.com), **[sin verificar]**:

- **Hick:** más opciones, más tiempo para decidir. Una acción principal por vista.
- **Fitts:** el tiempo hasta acertar depende de la distancia y del tamaño. Botones de 44 px o más,
  y las acciones frecuentes cerca de donde está el usuario.
- **Jakob:** el usuario espera que funcione como lo que ya conoce, como Anki o una pestaña normal.
- **Miller:** la memoria de trabajo es limitada. Sirve para agrupar, no como regla del «7».

### Gestalt y carga cognitiva
**[sin verificar]**

- Proximidad, similitud, región común: **el espacio agrupa antes que las líneas.**
- **Carga cognitiva** (Sweller): estudiar japonés ya es exigente (carga intrínseca). Todo lo demás
  (decoración, ruido, decisiones innecesarias) es carga extrínseca que hay que eliminar. En esta app
  es el criterio central.

## 4. Principios visuales y sus autores

**[sin verificar]**: proceden de las obras citadas.

| Autor | Principio | En esta app |
|---|---|---|
| **Josef Müller-Brockmann** (*Grid Systems in Graphic Design*) | Retícula, pocas medidas, alineaciones constantes; el orden genera ritmo | Un solo contenedor y un borde izquierdo. Todo se alinea con algo. Una escala de espaciado fija |
| **Robert Bringhurst** (*The Elements of Typographic Style*) | La tipografía sirve al texto. Escala con razón, medida de 45–75 caracteres, interlineado proporcional | Escala tipográfica corta. Párrafos con medida cómoda. Con japonés y latín mezclados, cuidar el tamaño relativo y el interlineado (extrapolación, porque Bringhurst es latino) |
| **Josef Albers** (*Interaction of Color*) | El color es relativo: la misma tinta cambia según su contexto | Juzgar los colores en capturas reales, no en muestras. Pocos colores, cada uno con una función |
| **Edward Tufte** (*The Visual Display of Quantitative Information*) | Proporción datos-tinta: quitar lo que no informa | Fuera bordes, fondos y adornos redundantes. Mejor densidad bien ordenada que muchos paneles |
| **Dieter Rams** (10 principios) | «Menos, pero mejor»: honesto, discreto, minucioso | Cada elemento justifica su existencia. Si dudas, quítalo |
| **Kenya Hara** (*Designing Design*, *White*); **MUJI**; **Ikko Tanaka** | El vacío (空) como receptáculo que invita a llenarlo; «esto está bien», no «esto es lo mejor»; geometría y color con contención | El vacío concentra la atención en el kanji o la tarjeta. **Nada de clichés:** el vacío no es «minimalismo zen» decorativo, ni sakura, pinceladas o rojo de sello como adorno |

## 5. Tipografía japonesa en pantalla

### Ruby (furigana)

Fuente: [W3C, Simple Placement of Japanese Ruby](https://www.w3.org/TR/simple-ruby/).

- **Tamaño:** la mitad de la base por defecto. En pantalla, que nunca baje de 10 px.
- **Mono-ruby:** una anotación por kanji, centrada. Si es más ancha que la base, no invade a los
  vecinos: se añade espacio.
- **Jukugo-ruby:** cada kanji con su lectura, y se permite el salto entre ellos.
- **Interlineado:** el ruby necesita más interlineado, sobre todo cuando hay ruby en líneas
  contiguas.

### Kinsoku y espaciado

[JLREQ](https://w3.org/TR/jlreq/), §3.1.7–8 y §3.2. **Las reglas concretas no se verificaron.**

- No partir palabras ni dejar puntuación al principio de una línea.
- Espaciar bien entre japonés y latín.

### Soporte en CSS (diciembre de 2026)

Todo como **mejora progresiva**: la app debe verse bien sin ello.

| Propiedad | Soporte | Notas |
|---|---|---|
| `ruby-align` y ruby que admite salto de línea | Baseline nueva: Chrome/Edge 128 y Safari 18.2 | [web-features](https://web-platform-dx.github.io/web-features-explorer/features/ruby-align) |
| `text-spacing-trim` | Chrome/Edge 123; no en Firefox ni Safari | [MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/text-spacing-trim) |
| `word-break: auto-phrase` | Solo Chrome 119+ | Exige `lang="ja"`; pensado para títulos cortos ([Chrome](https://developer.chrome.com/blog/css-i18n-features)) |
| `text-autospace` | Detrás de un flag en 2023 | Verificar antes de usar |
| `line-break: strict` | Sin confirmar | — |

### Mincho o gótica

La evidencia es débil y depende del tamaño:

- en LCD, la Mincho se leyó mejor a 12Q y 24Q, y la gótica a 16Q (Yamamoto, 2019, solo el
  resumen);
- una fuente de diseño universal (UD Digital Kyōkasho-tai) gustó más, pero no mejoró la
  comprensión ni la memoria
  ([J-STAGE, 2024](https://www.jstage.jst.go.jp/article/cogpsy/2024/0/2024_100/_article/-char/en)).

**Regla del proyecto:** Mincho para kanji grandes de estudio, que muestra el remate y el gancho de
los trazos; gótica por debajo de unos 20 px. **Comprobar siempre en capturas reales** con kanji de
trazos finos (待, 持, 特).

### Fuentes CJK y `lang="ja"`

- **El problema es el peso.** Google Fonts las sirve en trozos por `unicode-range`
  ([Google](https://developers.googleblog.com/google-fonts-launches-japanese-support/)). Para un
  conjunto cerrado de kanji vale un subconjunto propio (p. ej., Fontsource para Noto Serif JP).
- **Unificación Han:** sin `lang="ja"`, el navegador puede dibujar algunos kanji con formas chinas
  **[sin verificar en la investigación, es conocimiento general]**. Todo fragmento japonés lleva
  `lang="ja"`; además lo exige `auto-phrase`.

## 6. Color y accesibilidad

- **WCAG** ([1.4.3](https://www.w3.org/WAI/WCAG21/Understanding/contrast-minimum),
  [1.4.6](https://www.w3.org/WAI/WCAG21/Understanding/contrast-enhanced),
  [1.4.11](https://w3.org/WAI/WCAG22/Understanding/non-text-contrast)):
  - texto normal 4,5:1 (AA) y 7:1 (AAA);
  - texto grande (18 pt, o 14 pt en negrita) 3:1 (AA) y 4,5:1 (AAA);
  - componentes e iconos 3:1.
- **No depender solo del color** (1.4.1): un estado lleva además una forma, un texto o un icono.
- **Contrastes medidos en esta app:**
  - 朱 `#b8432f` sobre washi `#f7f4ed`: unos **4,9:1**, AA en texto normal;
  - nezumi `#6b665e` sobre washi: unos **5,2:1**, AA.
- **Colores tradicionales japoneses con contención:** un solo acento y neutros cálidos, sin
  «paletas japonesas» decorativas.

## 7. Aprender con repetición espaciada

La evidencia es de practicantes y débil: no inventar normas, probar con Ken.

- **Sin culpa:** las rachas optimizan abrir la app aunque sea para un repaso trivial. Mejor una
  vuelta amable tras una ausencia, retomando donde se dejó
  ([DEV](https://dev.to/qcrao/why-i-avoided-gamification-in-a-vocabulary-tool-for-adult-learners-dl6);
  [Smashing, 2026](https://smashingmagazine.com/2026/02/designing-streak-system-ux-psychology/)).
- **Una tarjeta mediocre empeora la adopción** (Andy Matuschak,
  [notas](https://notes.andymatuschak.org/z2evK9drA5aJp4tHcXgV4Pri6GAnEyWyb4YwS)). La calidad del
  contenido de cada cara importa más que la interfaz que la rodea.
- **Producir, no reconocer:** Escribir y Distinguir se practican produciendo, nunca eligiendo entre
  opciones (decisión del proyecto, de la pedagogía).
- Nada de gamificación al estilo de Duolingo: no encaja con una herramienta de estudio sobria.
