# Registro de decisiones de diseño

Cada decisión de diseño con su contexto y su porqué, de la más reciente a la más antigua. Los
agentes de diseño lo leen antes de proponer: una propuesta nueva dice qué decisiones sigue o rompe.
Las decisiones de arquitectura van en [`docs/decisions/`](../decisions/) (ADR).

Formato: **decisión**, *por qué* y origen. Si una decisión sustituye a otra, se dice.

## Diciembre de 2026

### Decididas por Ken el 6 de diciembre
- **Furigana en el menú** (sidebar, barra inferior y barra superior), con un ajuste de tres
  estados en el menú 私: **al pasar el ratón** (por defecto; en pantallas táctiles, siempre),
  siempre o nunca. *Primero intentas leer el kanji y miras la lectura solo si la necesitas.* En sans a **7 px** (a 10 y a 8 px Ken lo vio demasiado grande;
  el furigana del vocabulario sigue en 10 px), **cada lectura centrada sobre su kanji** (復 ふく,
  習 しゅう; 今日 entero, きょう) y sin ocupar sitio, así que el menú no se mueve al apagarlo. Se
  oculta con el menú colapsado. *Ayuda a leer
  el menú desde el primer día, y se apaga cuando ya no hace falta.*
- **«今日の課»** en lugar de «今課», que no es una palabra real del japonés.
- **Repaso con cabecera mínima:** una línea discreta con el tipo de tarjeta y los contadores, y la
  tarjeta centrada con el kanji grande. Ken eligió la opción B de Aiko; la A quitaba la cabecera
  entera. *El kanji sigue siendo el protagonista, pero se sabe dónde se está.*
- **Vocabulario:** un solo aviso de «palabras sin lectura» por lección, en lugar del ocre en cada
  fila, y filas de altura fija para que las dos columnas se alineen. *Si todo avisa, nada avisa.*
- **Título de la lección («L07») a `text-3xl`.** *Pesaba más que el contenido.*
- **«Se confunde con» con borde sólido.** *El discontinuo parecía un estado provisional.*
- **«Familia»** en lugar de «grupo para distinguir» en la interfaz. El modelo guarda el origen de
  cada familia: la guía (la importación) o la app.
- **Inicio (D1):** muestra el avance del libro (por ejemplo, «llevas un x % de Minna no Nihongo I»,
  y lo mismo para cada libro que se añada) y es el menú de acceso rápido a lo que toca hoy en la
  lección en curso.
- **La lección es la unidad en la interfaz (D2):** la barra superior dice «L05», no «S2», y las
  semanas pasan a ser fechas dentro del plan.

### Color y tipografía
- **朱 tiene un solo significado:** «hoy / ahora / aquí», la navegación y la pestaña activas y el
  kanji resaltado. Las etiquetas, «Eliminar» y los estados pasan a neutro (`nezumi`).
  *Si significa a la vez «hoy» y «peligro», pierde sentido.* (D6, PR #8)
- **Los errores y el botón «Otra vez» siguen en 朱.** *Es el color de alerta, y en «Otra vez»
  comunica «fallé».* (3 de diciembre)
- **Mincho solo para el japonés, y a partir de unos 20 px.** El latín va en la sans del sistema.
  *Las letras latinas de Noto Serif JP son pobres, y por debajo de 20 px los trazos de la Mincho se
  pierden.* (D7, PR #8 y #9)
- **Furigana legible:** `rt` de al menos 10 px, interlineado 2.1 y ruby solo sobre los kanji.
  *Antes salía a unos 7 px y chocaba con la línea de arriba.* (PR #9)
- **El punto ocre solo aparece cuando faltan lecturas o lección.** *Salía en 236 de 239 kanji y no
  informaba.* (PR #11)
- **Las palabras sin enlazar a sus kanji van en gris y sin subrayado.** *El subrayado parecía un
  enlace.* (PR #11)

### Composición
- **Un solo contenedor y un mismo borde izquierdo;** el Inicio y el Repaso como columnas de foco.
  *Antes, cada pantalla «saltaba» al cambiar.* (D8, PR #8)
- **En el repaso, el kanji es el protagonista:** unos 10rem sobre la cruz de guía, marco fino,
  contadores discretos y línea de progreso. *La acción no debe pesar más que el contenido.*
  (D5, PR #8)
- **Las lecciones sin escribir se agrupan en una línea.** *Lo que falta pesaba más que lo que hay.*
  (PR #9)

### Interacción
- **Pestañas en la lección** (Kanji, Vocabulario, Tarjetas, Checklist), en lugar de anclas que
  desplazan la página. *Pedido por Ken: subir y bajar era incómodo.* (PR #9)
- **«Estudiar tarjetas»** es la acción principal de la lección. Abre la pestaña Tarjetas y se oculta
  en ella. *La lección se abre para estudiar, no para editar.* (PR #9)
- **Modo edición con un interruptor por página** («Editar» / «Editando»), no al pasar el ratón.
  *Lo que se lee mil veces no debe competir con lo que se edita, y pasar el ratón no existe en
  pantallas táctiles.* (D4, PR #8)
- **El modo edición se recuerda entre páginas** hasta apagarlo o cerrar el navegador. *Se suelen
  corregir varias cosas seguidas, y «Eliminar» pide confirmación.* (3 de diciembre)
- **Repaso en modo foco en el escritorio:** sin menú lateral; Esc o «←» lo devuelven hasta la
  siguiente tarjeta. (D5, PR #8)
- **Menú lateral:** Inicio · Repaso · Plan sueltos, y dos desplegables, «漢字 Kanji» (Kanji,
  Palabras, Piezas, Distinguir) y «課 Lecciones». Sabidos, Pendientes y Difíciles son filtros de la
  lista de kanji y conservan su pantalla. *Pedido por Ken; el menú Kanji tenía 7 entradas.*
  (D3, PR #2 y #11)
- **Ficha de kanji:** ← → entre los kanji de la misma lección, «Eliminar» en la pantalla de edición,
  y el grupo se confirma desde la ficha («Confirmar como:»). (D9–D11, PR #11)
- **Sin gestos de deslizar para calificar.** *Chocan con el gesto de volver de iOS.* (ADR 0008)
- **Escribir y Distinguir se practican produciendo** (en papel o dibujando), nunca eligiendo entre
  opciones. *Elegir es reconocer, no recordar.* (Pedagogía, ADR 0008)

### Pendientes de decidir
- **Modo oscuro** (decidido que sí; falta diseñarlo) y `lang="ja"` en todo el texto japonés
  ([ADR 0008](../decisions/0008-web-primero-extensible-a-movil.md)).
