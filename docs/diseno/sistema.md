# Sistema de diseño

La fuente de verdad del aspecto y del comportamiento de la app. Los agentes de diseño lo leen
antes de proponer nada, y cada decisión nueva se anota en [`decisiones.md`](decisiones.md). Los
fundamentos de oficio (crítica, principios visuales, tipografía japonesa) están en
[`fundamentos.md`](fundamentos.md).

## 1. Para quién y para qué

- **Usuario:** Ken, un hispanohablante adulto que estudia japonés con *Minna no Nihongo I* en
  sesiones de estudio y en ratos sueltos. **Hoy usa la app en el computador.** El móvil vendrá
  después, y el diseño no debe cerrarle la puerta.
- **Objetivo:** aprender kanji y vocabulario y avanzar **lección a lección**
  ([ADR 0009](../decisions/0009-avance-por-lecciones.md)). La app es una herramienta de estudio,
  no de administración: lo que se lee mil veces pesa más que lo que se edita.
- **Carga cognitiva:** el japonés ya exige mucho. La interfaz tiene que desaparecer para que solo
  quede el contenido.

## 2. Principios

1. **El contenido es el protagonista.** En el repaso, el kanji es lo único importante de la
   pantalla. En cada vista hay una sola acción principal.
2. **間 (ma): el vacío sirve para concentrar.** El espacio en blanco guía la atención hacia lo que
   se estudia. No es decoración zen.
3. **Rigor tipográfico.** La identidad sale de una tipografía cuidada, no de motivos japoneses
   (nada de sakura, torii ni pinceladas). Mincho solo para el japonés, y solo en tamaños donde se
   lean sus trazos.
4. **Un color, un significado.** 朱 (shu) quiere decir «hoy / ahora / aquí» y alerta. El resto es
   tinta y papel.
5. **Estudiar antes que editar.** La edición se oculta detrás del interruptor «Editar». Se edita
   en el escritorio.
6. **Coherencia por encima de la novedad.** Antes de inventar, se reutiliza un componente o una
   decisión anterior. Romper una decisión exige decir cuál y por qué.
7. **Extensible al móvil sin construir para el móvil:** diseño responsivo, nada que funcione solo
   pasando el ratón por encima y nada que dependa solo del teclado.

## 3. Tokens (`app/assets/tailwind/application.css`)

### Color

| Token | Valor | Uso |
|---|---|---|
| `washi` 和紙 | `#f7f4ed` | Papel: el fondo |
| `kinari` 生成り | `#efe9dc` | Crudo: el menú lateral |
| `sumi` 墨 | `#24221f` | Tinta: el texto principal y las acciones principales |
| `nezumi` 鼠 | `#6b665e` | Texto secundario, etiquetas y estados neutros (contraste AA) |
| `shu` 朱 | `#b8432f` | **Solo** «hoy / ahora», la navegación activa, el kanji resaltado, la pestaña activa, los errores y el botón «Otra vez» |
| `kincha` 金茶 | `#9a6b25` | Avisos (faltan datos) |
| `matcha` 抹茶 | `#5f7a4c` | Completado |

Las transparencias de `sumi` (`sumi/10`, `sumi/15`) son para bordes y superficies. No se crean
colores nuevos sin una decisión.

### Tipografía

- `font-sans`: la sans del sistema para el latín, con Noto Sans JP para el japonés que no va en
  Mincho.
- `font-kanji` (Noto Serif JP, Mincho): **solo para el japonés, y a partir de unos 20 px.** Por
  debajo, gótica: los trazos horizontales de la Mincho desaparecen.
- **Furigana** (`.furigana`): `rt` a `max(0.6em, 10px)`, interlineado 2.1 y ruby solo sobre los
  kanji (el okurigana queda fuera).
- Las cabeceras en japonés no llevan espaciado entre letras (`tracking-normal`).

### Espacio y composición

- **Un único contenedor** (`LayoutHelper::CONTAINER`): `max-w-6xl`, el mismo borde izquierdo en
  todas las pantallas y en la barra superior.
- **Columna de foco** (`LayoutHelper::FOCUS_COLUMN`, `max-w-2xl` centrada) para el Inicio y el
  Repaso.
- Objetivos de clic de 44 px o más.

### Elementos con carácter

- **Cruz de guía** (`kanji-guide`): la cruz de los cuadernos de caligrafía detrás de un kanji
  grande. Es el mejor tratamiento visual de la app y el modelo para mostrar kanji.
- **Sello 今日:** marca el día de hoy en el plan.

## 4. Componentes y patrones

| Patrón | Dónde | Regla |
|---|---|---|
| `Ui::PageHeaderComponent` | Cabecera de página | Título y una acción principal |
| `Ui::EmptyStateComponent` | Listas vacías | Explica y ofrece una salida (p. ej., «Ir al repaso») |
| `Ui::BadgeComponent` | Estados | Tonos neutros. `shu` solo para alertas |
| Tarjeta de repaso (`Srs::ReviewCardComponent`) | /review y lecciones | `standalone:` en /review (modo foco, teclado en toda la ventana). Dentro de una lección, el teclado solo funciona con el foco |
| Pestañas (`tabs_controller`) | Lección | WAI-ARIA, el ancla elige la pestaña, el servidor pinta la activa, sin parpadeo |
| Segmentos (`segment_class`) | Filtros | Activo: `bg-sumi/10 font-semibold text-sumi ring-1 ring-sumi/40` |
| Modo edición | Todo lo editable | `data-edit-only` + interruptor «Editar» / «Editando» |
| Modo foco | /review | Sin menú lateral. Esc o «←» lo devuelven |
| Navegación | Menú lateral | Inicio · Repaso · Plan sueltos; desplegables «漢字 Kanji» y «課 Lecciones» |

## 5. Cómo se decide

1. Se plantea el objetivo de la pantalla o del cambio, en una frase.
2. Los agentes de diseño critican **capturas reales** con el método de
   [`fundamentos.md`](fundamentos.md) y proponen 2–3 opciones realmente distintas, diciendo qué
   decisiones anteriores siguen o rompen.
3. **Ken decide.**
4. La decisión se anota en [`decisiones.md`](decisiones.md) con su porqué y, si cambia un token o
   un patrón, se actualiza este documento.

El desempeño de los agentes de diseño se mide como se explica en [`evaluacion.md`](evaluacion.md).
