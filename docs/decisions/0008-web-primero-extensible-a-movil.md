# 0008. Web primero, extensible al móvil

- **Estado:** aceptada
- **Fecha:** 2026-12-01

## Contexto

Ken quiere usar la app en el móvil algún día. El equipo de agentes (arquitecto, diseño de
interacción, diseño visual, pedagogía, estudiante y evaluador) comparó cuatro vías: web
responsiva + PWA, Hotwire Native, Capacitor y app nativa o multiplataforma contra una API.

## Decisiones

- **La prioridad es la app web,** responsiva y táctil, pensada para extenderse al móvil.
- **Ruta:** web responsiva → PWA mínima (icono en la pantalla de inicio) cuando haya
  servidor → Hotwire Native solo si la PWA se queda corta. Se descartan Capacitor (va
  contra Hotwire) y una app nativa contra una API (dos interfaces y la lógica de repaso
  duplicada para un solo usuario).
- **Se asume conexión** al usar la app. El repaso sin conexión queda fuera de alcance.
- **FSRS solo en el servidor** (ADR 0004). El cliente nunca calcula intervalos.
- **Hosting:** preferencia por AWS, se decidirá más adelante. Antes de exponer la app a
  internet hacen falta copias externas con una restauración probada, la migración
  verificada de los datos locales, autenticación y la zona horaria fijada.
- El trabajo se hace en la rama `experimental/web-movil`.

## Decisiones de diseño (de Ken)

| Tema | Decisión |
|---|---|
| Navegación móvil | Barra inferior: Inicio · Repaso (con contador) · Plan · Más. El cajón lateral queda para el escritorio. |
| Edición | Solo en el escritorio. En el móvil se consulta todo, sin botones de editar. |
| Kanji de las tarjetas | Mincho (`font-kanji`) a partir de 20 px; gótica por debajo. |
| Modo oscuro | Sí, con tokens semánticos (`paper`, `surface`, `ink`, `ink-muted`, `accent`). |
| Acento | 朱 (`shu`) como único acento. |
| Gestos | Sin gestos de deslizar para calificar (chocan con el gesto de volver de iOS). |

Requisitos pedagógicos: Escribir y Distinguir se practican produciendo (papel o dibujo),
nunca eligiendo entre opciones. Las vencidas van antes que las nuevas.

## Pendiente (en orden)

1. ~~Repaso táctil~~ (hecho: barra fija, tocar para girar, sin pistas de teclado en táctil).
2. ~~Barra de navegación inferior y modo enfocado durante el repaso~~ (hecho: Inicio · Repaso
   con contador · Plan · Más, que abre el cajón lateral; en /review, sin cabecera ni barra y
   con «←» al inicio).
3. `lang="ja"` en todo el texto japonés y fuentes servidas por la app (subconjunto de Noto).
4. Tokens semánticos de color y modo oscuro.
5. ~~Ocultar la edición en el móvil~~ (hecho: crear, editar y borrar con `max-lg:hidden`;
   las rutas siguen disponibles; Pendientes no aparece en el cajón del móvil porque
   allí todo es completar).
