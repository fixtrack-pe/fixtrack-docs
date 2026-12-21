# Capítulo 4. Product Design

Este capítulo muestra cómo se ve y cómo se usa FixTrack. Primero define los principios y estándares que guían el diseño; después presenta la guía de estilo, la arquitectura de la información, las pantallas y el prototipo. Cada pantalla indica qué user stories del capítulo 3 cubre.

## 4.1 Principios de diseño y estándares aplicados

El diseño de FixTrack sigue los estándares y principios de la Tabla 4.1. Las secciones 4.1.1 a 4.1.7 explican cómo se aplica cada uno, y la sección 4.8 registra la evaluación de las pantallas contra ellos.

| Estándar o principio | Autor o fuente | Para qué se usa en FixTrack |
|---|---|---|
| 10 heurísticas de usabilidad | Jakob Nielsen, Nielsen Norman Group (S57) | Base del diseño y de la evaluación heurística |
| 8 reglas de oro del diseño de interfaces | Ben Shneiderman (S58) | Complementa a Nielsen en usabilidad universal, cierre de diálogos y control del usuario |
| Leyes de UX | Jon Yablonski, *Laws of UX* (S59) | Decisiones de tamaño, cantidad de opciones, agrupación y tiempos de respuesta |
| WCAG 2.2, nivel AA | W3C (S60) | Accesibilidad; es el requisito NF01 |
| Material Design 3 | Google (S61) | Sistema de diseño: color, grilla, componentes y tamaños táctiles |
| Buenas prácticas de formularios | web.dev de Google y guías de accesibilidad (S62) | Registro de órdenes, presupuestos y datos del cliente |
| Reglas del proyecto | Capítulos 2 y 3 de este informe | Trazabilidad, lenguaje ubicuo y contexto de los usuarios |

*Tabla 4.1. Estándares y principios de diseño aplicados.*

### 4.1.1 Heurísticas de usabilidad de Nielsen

Las diez heurísticas de Nielsen son pautas generales, basadas en cómo las personas perciben y procesan la información, que NN/g recomienda para diseñar y evaluar interfaces (S57).

| # | Heurística | Aplicación en FixTrack |
|---|---|---|
| H1 | Visibilidad del estado del sistema | El estado de la orden se muestra siempre como una línea de tiempo con los estados de la Figura 9. Cada acción confirma su resultado («Presupuesto enviado por WhatsApp») y las esperas muestran un indicador de carga. |
| H2 | Coincidencia con el mundo real | Los textos usan el lenguaje ubicuo de la sección 3.2 y palabras del cliente: «presupuesto», «listo para recoger», «repuesto original». Sin jerga técnica ni términos en inglés en la vista del cliente. |
| H3 | Control y libertad del usuario | Todo flujo tiene «Cancelar» y todo modal una salida visible. Un cambio de estado por error se puede deshacer durante unos segundos desde el aviso de confirmación. |
| H4 | Consistencia y estándares | Los mismos componentes, colores, íconos y posiciones en todas las pantallas. Se siguen convenciones conocidas, como el seguimiento de un pedido de delivery. |
| H5 | Prevención de errores | Confirmación antes de acciones con consecuencias: rechazar un presupuesto, entregar un equipo o marcarlo como abandonado. Campos con formato y valores por defecto (vigencia de 7 días). |
| H6 | Reconocer antes que recordar | El cliente no memoriza su código: llega por el QR o el enlace del WhatsApp. Las etiquetas de los campos siempre están visibles y las opciones frecuentes se muestran, no se escriben. |
| H7 | Flexibilidad y eficiencia de uso | El técnico tiene búsqueda rápida por código, cliente o teléfono y filtros por estado. El cliente solo ve lo que necesita. |
| H8 | Diseño estético y minimalista | Cada pantalla tiene una acción principal destacada. La información secundaria va plegada o en un segundo nivel. |
| H9 | Ayudar a reconocer y corregir errores | Los mensajes de error usan lenguaje simple, sin códigos, dicen cuál es el problema y cómo resolverlo: «El teléfono debe tener 9 dígitos». |
| H10 | Ayuda y documentación | Ayuda breve en el lugar donde se necesita, como «¿Dónde encuentro mi código?», en vez de manuales. |

*Tabla 4.2. Aplicación de las heurísticas de Nielsen.*

### 4.1.2 Reglas de oro de Shneiderman

Cinco de las ocho reglas de Shneiderman (S58) coinciden con heurísticas de Nielsen. Se aplican además las tres restantes, que agregan criterios propios:

- **Usabilidad universal.** El sistema sirve tanto a un dueño de taller con poca práctica digital, como Jorge (Figura 2), como a un técnico que registra muchas órdenes al día.
- **Diálogos que producen cierre.** Cada flujo termina con una confirmación clara de qué pasó y qué sigue: «Presupuesto aprobado. Te avisaremos por WhatsApp cuando tu equipo esté listo».
- **Control en manos del usuario.** Nada ocurre sin que el usuario lo decida: los avisos al cliente se envían porque el técnico cambia el estado, y el sistema no aprueba ni rechaza nada por su cuenta.

### 4.1.3 Leyes de UX

| Ley | Qué dice (S59) | Aplicación en FixTrack |
|---|---|---|
| Ley de Fitts | El tiempo para alcanzar un objetivo depende de su tamaño y de su distancia. | Los botones principales son grandes y, en móvil, quedan al alcance del pulgar. Las acciones destructivas se separan de las principales. |
| Ley de Hick | Decidir toma más tiempo cuantas más opciones hay. | El registro de una orden se divide en pasos (cliente, equipo, falla). Cada pantalla muestra pocas opciones a la vez. |
| Ley de Jakob | Los usuarios esperan que un sitio funcione como los que ya conocen. | El seguimiento se parece al de un pedido de delivery. Los avisos llegan por WhatsApp, el canal que el cliente ya usa. |
| Ley de Miller | La memoria de trabajo retiene pocos elementos a la vez. | Menús de siete opciones como máximo. La información de una orden se agrupa en bloques. |
| Umbral de Doherty | La interacción es fluida cuando el sistema responde en menos de 400 ms. | Respuesta inmediata a cada acción. Si algo tarda más, se muestran esqueletos de carga o una barra de progreso. |
| Proximidad y región común (Gestalt) | Lo que está cerca o dentro de un mismo contenedor se percibe como un grupo. | Los datos del equipo, del cliente y del presupuesto van en tarjetas separadas. |

*Tabla 4.3. Aplicación de las leyes de UX.*

### 4.1.4 Accesibilidad: WCAG 2.2 nivel AA

FixTrack cumple las pautas WCAG 2.2 del W3C en el nivel AA, como exige el requisito NF01 (S60). En el diseño esto se traduce en:

- **Contraste.** Al menos 4.5:1 en texto normal y 3:1 en texto grande, íconos y bordes de campos. Cada par de colores de la paleta se verifica en la sección 4.2.
- **Tamaño de objetivo (criterio 2.5.8).** Todo elemento que se toca o se hace clic mide al menos 24 × 24 píxeles. FixTrack usa 48 × 48, el tamaño de Material Design (sección 4.1.5).
- **Foco no tapado (criterio 2.4.11).** El elemento que recibe el foco del teclado nunca queda oculto detrás de barras fijas, como el encabezado o una barra inferior.
- **Movimientos de arrastre (criterio 2.5.7).** Lo que se hace arrastrando también se puede hacer con un clic. Si el tablero de órdenes permite arrastrar tarjetas entre estados, cada tarjeta tiene también la opción «Mover a…».
- **El color no es el único indicador.** Cada estado de la orden y del presupuesto lleva ícono y texto, además de color.
- **Foco visible y textos alternativos** en todos los elementos interactivos e imágenes.

### 4.1.5 Sistema de diseño: Material Design 3

FixTrack usa Material Design 3 (S61) con la paleta del proyecto (sección 4.2):

- **Roles de color.** Los colores se asignan por función (*primary*, *secondary*, *surface*, *error*, etc.) y no por pantalla, para mantener la consistencia (H4).
- **Grilla de 8 dp.** Los márgenes, espaciados y tamaños son múltiplos de 8 dp; los ajustes finos, de 4 dp. Un dp (*density-independent pixel*) es una unidad que mide lo mismo físicamente en cualquier pantalla.
- **Objetivos táctiles de 48 × 48 dp,** con al menos 8 dp de separación entre ellos.
- **Clases de tamaño de ventana.** Material 3 agrupa las pantallas en tres clases: compacta (celular), mediana (tablet) y expandida (escritorio). La vista del cliente se diseña primero para la compacta y la del taller para la expandida, con su versión para celular.
- **Componentes estándar:** botones *filled*, *outlined* y *text* según su jerarquía, tarjetas, *chips* para los estados, *snackbars* para las confirmaciones y diálogos para las acciones que piden confirmación.

### 4.1.6 Formularios

Los formularios siguen estas prácticas (S62):

- La etiqueta va encima del campo, siempre visible. El texto de ejemplo (*placeholder*) nunca reemplaza a la etiqueta.
- Los errores se muestran junto al campo que los causa, en lenguaje simple y con la forma de corregirlos (H9). Al enviar un formulario con errores, el foco va al primer campo inválido.
- Los campos opcionales se marcan con «(opcional)», en vez de marcar los obligatorios con asterisco.
- Cada campo usa el tipo de entrada adecuado, para que el celular muestre el teclado correcto: numérico para el teléfono, de correo para el email.
- Los formularios largos se dividen en pasos con un indicador de progreso («Paso 2 de 3»).

### 4.1.7 Reglas del proyecto

Además de los estándares externos, el diseño cumple siete reglas que salen de los capítulos 2 y 3:

1. **Trazabilidad.** Cada pantalla indica qué user stories cubre, y ninguna story funcional queda sin pantalla.
2. **Lenguaje ubicuo.** Los textos de la interfaz usan los términos de la sección 3.2.
3. **El cliente primero en celular.** El cliente llega desde un WhatsApp o un QR (Figuras 3 y 5), así que su vista se diseña primero para celular.
4. **Cinco estados por pantalla.** Cada pantalla se diseña en su estado normal, vacío, de carga, de error y de éxito, no solo en el ideal.
5. **Dos idiomas.** Los textos dejan espacio para el español y el inglés (US04, US23).
6. **Datos ficticios.** Los mockups no usan nombres, teléfonos ni equipos de personas reales.
7. **Multi-tenant.** La vista del cliente muestra el nombre y el logo del taller; la marca FixTrack queda en segundo plano.

## 4.2 Guía de estilo

Paleta Material 3, tipografía, logo, iconografía y tono de voz.

> Pendiente. Se completa en la rama `feature/chapter-04-product-design`.

## 4.3 Arquitectura de la información

Organización del contenido, navegación, etiquetado y búsqueda de la landing y de la aplicación.

> Pendiente. Se completa en la rama `feature/chapter-04-product-design`.

## 4.4 Landing page

Wireframes y mockups de la landing page, con las user stories que cubre cada sección.

> Pendiente. Se completa en la rama `feature/chapter-04-product-design`.

## 4.5 Aplicación web: taller

Wireframes, mockups y user flows del dueño y del técnico.

> Pendiente. Se completa en la rama `feature/chapter-04-product-design`.

## 4.6 Aplicación web: cliente

Wireframes, mockups y user flows del seguimiento de la orden y de la aprobación del presupuesto.

> Pendiente. Se completa en la rama `feature/chapter-04-product-design`.

## 4.7 Prototipo navegable

Enlace y recorrido del prototipo que se usa en las pruebas de usabilidad.

> Pendiente. Se completa en la rama `feature/chapter-04-product-design`.

## 4.8 Evaluación heurística

Revisión de cada pantalla contra los principios de la sección 4.1. Cada problema se califica con la escala de severidad de Nielsen, de 0 (no es un problema) a 4 (catastrófico), y los de severidad 3 y 4 se corrigen antes de cerrar el capítulo.

> Pendiente. Se completa en la rama `feature/chapter-04-product-design`.
