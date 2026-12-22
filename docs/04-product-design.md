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

1. **Trazabilidad.** Cada pantalla indica qué user stories cubre, y ninguna story funcional queda sin pantalla. Falta una: US39 (reingreso por garantía, Sprint 8) se agregó al backlog durante la revisión del diseño y su pantalla está pendiente.
2. **Lenguaje ubicuo.** Los textos de la interfaz usan los términos de la sección 3.2.
3. **El cliente primero en celular.** El cliente llega desde un WhatsApp o un QR (Figuras 3 y 5), así que su vista se diseña primero para celular.
4. **Cinco estados por pantalla.** Cada pantalla se diseña en su estado normal, vacío, de carga, de error y de éxito, no solo en el ideal.
5. **Dos idiomas.** Los textos dejan espacio para el español y el inglés (US04, US23).
6. **Datos ficticios.** Los mockups no usan nombres, teléfonos ni equipos de personas reales.
7. **Multi-tenant.** La vista del cliente muestra el nombre y el logo del taller; la marca FixTrack queda en segundo plano.

## 4.2 Guía de estilo

La guía de estilo se guarda como `design/DESIGN.md` en el repositorio fixtrack-docs. Es el mismo archivo que se cargó en Stitch como sistema de diseño, así que los mockups y el código usan los mismos valores.

### 4.2.1 Paleta de color

La paleta «Taller confiable» se generó con la herramienta de color de Material 3 a partir de dos colores semilla: turquesa `#2DD4BF` (primario) y ámbar `#F59E0B` (terciario). Se usa la regla 60-30-10: 60 % de superficies neutras, 30 % de neutros secundarios y 10 % de color de marca. La aplicación usa el modo claro por defecto y la landing el modo oscuro.

| Rol | Modo claro | Modo oscuro | Uso |
|---|---|---|---|
| primary / on-primary | `#006B5F` / `#FFFFFF` | `#57F1DB` / `#003731` | Botón principal, enlaces, foco |
| primary-container | `#2DD4BF` | `#2DD4BF` | Paso actual, ítem activo del menú, resaltes |
| secondary | `#4A635E` | `#B1CCC6` | Acciones y textos secundarios |
| tertiary-container | `#FFAD3A` | `#FFAD3A` | Acentos de marca (ámbar) |
| error / on-error | `#BA1A1A` / `#FFFFFF` | `#FFB4AB` / `#690005` | Errores y acciones destructivas |
| surface / on-surface | `#F4FBF8` / `#171D1B` | `#0E1513` / `#DDE4E1` | Fondo y texto principal |
| surface-container-low | `#EFF5F2` | `#171D1B` | Tarjetas |
| outline | `#6C7A76` | `#869490` | Bordes de campos y botones *outlined* |
| success-container | `#64FCBF` / `#002114` | `#005138` / `#64FCBF` | Aprobado, Listo para recoger |
| warning-container | `#FFDF9F` / `#261A00` | `#5B4300` / `#FFDF9F` | Pendiente, Esperando aprobación |

*Tabla 4.4. Roles de color de la paleta Material 3 de FixTrack.*

**Contraste (WCAG 1.4.3).** El texto principal sobre la superficie llega a 16.3:1 en modo claro y 14.3:1 en modo oscuro, y el texto del botón principal a 6.4:1 y 9.4:1. El turquesa `#2DD4BF` no alcanza el contraste mínimo como fondo de un botón con texto blanco, por eso en modo claro el botón principal usa `#006B5F` y el turquesa queda solo para contenedores y resaltes.

### 4.2.2 Tipografía

| Estilo | Tamaño / interlineado | Uso |
|---|---|---|
| Display | 36 / 44 | Título del hero de la landing |
| Headline | 28 / 36 y 24 / 32 | Títulos de página |
| Title | 22 / 28 y 16 / 24 seminegrita | Títulos de tarjetas |
| Body | 16 / 24 y 14 / 20 | Texto general |
| Label | 14 / 20 y 12 / 16 medio | Botones, chips, etiquetas de campos |

*Tabla 4.5. Escala tipográfica.*

Toda la interfaz usa **Inter**, una fuente libre de Google Fonts pensada para pantallas, con números tabulares para alinear precios y fechas. Los códigos de seguimiento (por ejemplo `7K2M-9QXA-C4RB1`) usan **JetBrains Mono**, una fuente monoespaciada que evita confundir caracteres parecidos.

### 4.2.3 Espaciado, forma y componentes

- **Grilla de 8 dp** con ajustes de 4 dp; márgenes de 16 px en celular y 24 px en escritorio; ancho máximo del contenido de 1200 px.
- **Radios:** 12 px en tarjetas, 8 px en campos y chips, botones en forma de píldora.
- **Elevación:** superficies planas con contenedores tonales; solo los diálogos y menús llevan sombra.
- **Botones:** *filled* para la acción principal (uno por pantalla), *outlined* para la secundaria y *text* para la terciaria. Las acciones destructivas usan el color de error y se separan de la principal.
- **Chips de estado:** cada estado de la orden y del presupuesto tiene ícono, texto y color (sección 4.1.4).
- **Línea de tiempo** vertical para el historial de la orden, **snackbars** para las confirmaciones y **diálogos** para las acciones con consecuencias.
- **Íconos:** de línea (Material Symbols, estilo *outlined*), sin recuadro de fondo, en el color primario o en el del texto.
- **Navegación:** en la aplicación del taller, un *navigation rail* (barra lateral de íconos con texto) en escritorio y una barra inferior en celular; en la vista del cliente, una barra superior con el nombre y el logo del taller.

**Logo.** Se usa el logo aprobado de FixTrack (concepto «F de rutas»): la versión para fondo oscuro en la landing y en el panel de inicio de sesión, y la versión para fondo claro en la vista del cliente. En la vista del cliente aparece el logo del taller, y FixTrack solo en el pie de página.

**Movimiento.** Los mockups muestran el estado de reposo de cada pantalla; las animaciones se construyen en la implementación con estas reglas: duran entre 150 y 300 ms, sirven para orientar (un paso que se completa, un aviso que entra, un panel que se abre) y no para decorar, y se desactivan si el usuario activó «reducir movimiento» en su sistema operativo (la preferencia `prefers-reduced-motion` del navegador). Así una animación futura, como la del panel de inicio de sesión, ya tiene un criterio que seguir.

### 4.2.4 Tono de voz

Los textos están en español de Perú, tratan de «tú» y son cortos. Cada mensaje dice qué pasó y qué sigue («Presupuesto aprobado. Te avisaremos por WhatsApp cuando tu equipo esté listo»), usa los términos del lenguaje ubicuo (sección 3.2) y, si es un error, cómo corregirlo («No encontramos ese código. Revisa que esté completo»).

## 4.3 Arquitectura de la información

FixTrack tiene tres espacios con públicos distintos: la landing (visitantes), la aplicación del taller (dueño, recepcionista y técnico) y la vista del cliente. La Figura 16 muestra sus pantallas y cómo se llega a cada una.

```mermaid
flowchart TB
    subgraph LANDING["Landing (fixtrack.pe)"]
        L1["L1 Landing"]
    end
    subgraph TALLER["Aplicación del taller"]
        A1["A1 Registro del taller"]
        A2["A2 Inicio de sesión"]
        A2R["A2 Recuperar contraseña"]
        A3["A3 Órdenes"]
        A4["A4 Nueva orden (3 pasos)"]
        A5["A5 Detalle de la orden"]
        A6["A6 Diagnóstico y presupuesto"]
        A7["A7 Configuración"]
        A8["A8 Personal"]
    end
    subgraph CLIENTE["Vista del cliente"]
        C1["C1 Página del taller y consulta"]
        C2["C2 Seguimiento"]
        C3["C3 Aprobar presupuesto"]
        C3R["C3 Presupuesto en solo lectura"]
        C4["C4 Cuenta y Mis reparaciones"]
    end
    N1["N1 Avisos WhatsApp y correo"]
    L1 --> A1
    L1 --> A2
    A1 --> A3
    A2 --> A3
    A2 -.-> A2R
    A3 --> A4
    A3 --> A5
    A4 --> A5
    A5 --> A6
    A3 -.-> A7
    A3 -.-> A8
    A6 --> N1
    A5 --> N1
    N1 --> C2
    N1 --> C3
    C1 --> C2
    C2 --> C3R
    C2 --> C4
```

*Figura 16. Mapa de pantallas de FixTrack.*

**Navegación del taller.** El *navigation rail* tiene cuatro destinos: Órdenes, Nueva orden, Configuración y Personal, menos de siete opciones, como pide la ley de Miller. La búsqueda por código, cliente o teléfono está siempre en la barra superior (H7). El detalle de la orden y el editor de presupuesto se abren desde la lista de órdenes y muestran una ruta de navegación (*breadcrumb*: «Órdenes / 7K2M-9QXA-C4RB1»).

**Navegación del cliente.** El cliente no navega por un menú: llega directo a la pantalla que necesita desde el enlace del WhatsApp, el correo o el QR (H6). La página pública del taller (C1) es la única entrada manual, con el campo del código de seguimiento.

**Etiquetado.** Todas las etiquetas usan el lenguaje ubicuo (sección 3.2): «Orden», «Presupuesto», «Diagnóstico», «Listo para recoger». Los estados se llaman igual en la aplicación del taller, en la vista del cliente y en los avisos.

## 4.4 Landing page

Cada pantalla se diseñó primero como *wireframe* (boceto en escala de grises que solo define la estructura) y después como *mockup* (versión final con la paleta, la tipografía y los componentes de la sección 4.2). El archivo de Figma enlazado en la sección 4.7 es la versión de referencia del diseño. Las primeras pantallas se generaron en Stitch, la herramienta de diseño con IA de Google, a partir del archivo `design/DESIGN.md`; se corrigieron en HTML (logo real, capturas del producto y los hallazgos de la sección 4.8) y se pasaron a Figma. Ese HTML está en `design/screens/` del repositorio, junto a la exportación original (`design/stitch-export.zip`).

La regla de los cinco estados (sección 4.1.7) se aplicó a las pantallas principales: carga (A3 y C2), vacío (A3), error (A2 y C1) y éxito (A4 paso 3 y C3 aprobado). Las demás pantallas reutilizan los mismos patrones (filas de esqueleto, mensaje vacío con una acción, error junto al campo y confirmación con el siguiente paso), así que no se dibujaron una por una. También se diseñaron los diálogos y el menú de A5 y una vista del seguimiento para cada estado de la orden, de modo que el ciclo de vida de la Figura 9 se puede recorrer completo en el prototipo. Las pantallas que más se usan en celular (la landing, la lista y el detalle de órdenes) tienen además su versión para la clase de ventana compacta. En total son 44 pantallas.

### 4.4.1 L1 Landing page

**User stories:** US01, US02, US03, US04.

La landing usa el modo oscuro de la paleta. El *hero* (la primera sección visible) presenta la propuesta de valor con el video en bucle y una sola acción principal, «Registrar mi taller gratis» (H8). Las pestañas «Para talleres» y «Para clientes» muestran los beneficios de cada segmento sin mezclarlos (US02, ley de Hick). La sección «Cómo funciona» resume el proceso en tres pasos, y el selector ES | EN está siempre en el encabezado (US04). Para mostrar «un panel claro para tu equipo y una vista simple para tu cliente», la laptop y el celular contienen capturas reales de los mockups A3 y C2 en lugar de rectángulos de relleno (H2).

![L1 Landing page: wireframe](../assets/images/fig-17-l1-landing-wireframe.png)

*Figura 17. L1 Landing page: wireframe.*

![L1 Landing page: mockup](../assets/images/fig-18-l1-landing-mockup.png)

*Figura 18. L1 Landing page: mockup.*


### 4.4.2 L1 Landing page en celular

**User stories:** US01, US02, US03, US04.

En celular la landing apila las secciones en una sola columna, el menú pasa a un botón de hamburguesa y la acción principal «Registrar mi taller gratis» queda arriba, al alcance del pulgar (ley de Fitts). Muchos visitantes llegan desde el teléfono, así que esta versión pesa tanto como la de escritorio.

![L1 Landing page en celular: wireframe y mockup](../assets/images/fig-19-l1-landing-movil.png)

*Figura 19. L1 Landing page en celular: wireframe y mockup.*

## 4.5 Aplicación web: taller

La aplicación del taller se diseñó para escritorio, la clase de ventana expandida de Material 3. Todas las pantallas comparten el *navigation rail* con cuatro destinos, la búsqueda en la barra superior y el selector de idioma (US23).

### 4.5.1 A1 Registro del taller

**User stories:** US20.

El panel izquierdo de A1 y A2 lleva el logo de FixTrack y una captura del seguimiento del cliente (C2), que muestra lo que el taller va a ofrecer. El registro del taller se divide en dos pasos («Taller» y «Tu cuenta») para no mostrar todos los campos a la vez (ley de Hick). La dirección de la página pública (`fixtrack.pe/taller-electro-lima`) confirma en el momento si está disponible (H1).

![A1 Registro del taller: wireframe](../assets/images/fig-20-a1-registro-taller-wireframe.png)

*Figura 20. A1 Registro del taller: wireframe.*

![A1 Registro del taller: mockup](../assets/images/fig-21-a1-registro-taller-mockup.png)

*Figura 21. A1 Registro del taller: mockup.*


### 4.5.2 A1 Registro del taller, paso 2: tu cuenta

**User stories:** US20.

El segundo paso crea la cuenta del dueño. La contraseña muestra su requisito antes de escribirla, al menos 15 caracteres como pide NF03, y el formulario pide aceptar la política de privacidad según la Ley 29733. «Atrás» permite volver al paso 1 sin perder lo escrito (H3).

![A1 Registro del taller, paso 2: tu cuenta: wireframe](../assets/images/fig-22-a1-registro-cuenta-wireframe.png)

*Figura 22. A1 Registro del taller, paso 2: tu cuenta: wireframe.*

![A1 Registro del taller, paso 2: tu cuenta: mockup](../assets/images/fig-23-a1-registro-cuenta-mockup.png)

*Figura 23. A1 Registro del taller, paso 2: tu cuenta: mockup.*


### 4.5.3 A2 Inicio de sesión

**User stories:** US21.

El error de inicio de sesión aparece junto al campo, en lenguaje simple y con la forma de corregirlo (H9). No dice cuál de los dos datos falló, para no revelar qué correos están registrados, como pide el escenario 2 de US21.

![A2 Inicio de sesión: wireframe](../assets/images/fig-24-a2-inicio-sesion-wireframe.png)

*Figura 24. A2 Inicio de sesión: wireframe.*

![A2 Inicio de sesión: mockup](../assets/images/fig-25-a2-inicio-sesion-mockup.png)

*Figura 25. A2 Inicio de sesión: mockup.*


### 4.5.4 A2 Recuperar la contraseña

**User stories:** US38.

La pantalla pide solo el correo y responde siempre con el mismo mensaje, exista o no la cuenta, para no revelar qué correos están registrados (escenario 1 de US38). El mensaje dice cuánto dura el enlace (H1).

![A2 Recuperar la contraseña: wireframe](../assets/images/fig-26-a2-recuperar-contrasena-wireframe.png)

*Figura 26. A2 Recuperar la contraseña: wireframe.*

![A2 Recuperar la contraseña: mockup](../assets/images/fig-27-a2-recuperar-contrasena-mockup.png)

*Figura 27. A2 Recuperar la contraseña: mockup.*


### 4.5.5 A2 Crear una nueva contraseña

**User stories:** US38.

Al abrir el enlace, el usuario crea la contraseña nueva con el mismo requisito de 15 caracteres. La pantalla avisa que se cerrarán las demás sesiones abiertas, para que no sea una sorpresa (H1, escenario 2 de US38).

![A2 Crear una nueva contraseña: wireframe](../assets/images/fig-28-a2-nueva-contrasena-wireframe.png)

*Figura 28. A2 Crear una nueva contraseña: wireframe.*

![A2 Crear una nueva contraseña: mockup](../assets/images/fig-29-a2-nueva-contrasena-mockup.png)

*Figura 29. A2 Crear una nueva contraseña: mockup.*


### 4.5.6 A3 Lista de órdenes

**User stories:** US07, US10.

La lista de órdenes es la pantalla de inicio del taller. Los chips de filtro muestran cuántas órdenes hay en cada estado, por ejemplo «Esperando aprobación (3)» (H1), y las órdenes sin técnico ofrecen «Asignar» en la misma fila (H7).

![A3 Lista de órdenes: wireframe](../assets/images/fig-30-a3-ordenes-wireframe.png)

*Figura 30. A3 Lista de órdenes: wireframe.*

![A3 Lista de órdenes: mockup](../assets/images/fig-31-a3-ordenes-mockup.png)

*Figura 31. A3 Lista de órdenes: mockup.*


### 4.5.7 A3 Lista de órdenes cargando

**User stories:** US07.

Mientras llegan los datos, la tabla muestra filas de esqueleto (rectángulos grises animados con la forma del contenido) en vez de una pantalla en blanco o un indicador que gira. Así el usuario ve que el sistema está trabajando y sabe qué va a aparecer (H1, umbral de Doherty).

![A3 Lista de órdenes cargando: wireframe](../assets/images/fig-32-a3-ordenes-cargando-wireframe.png)

*Figura 32. A3 Lista de órdenes cargando: wireframe.*

![A3 Lista de órdenes cargando: mockup](../assets/images/fig-33-a3-ordenes-cargando-mockup.png)

*Figura 33. A3 Lista de órdenes cargando: mockup.*


### 4.5.8 A3 Lista de órdenes sin órdenes

**User stories:** US07.

El estado vacío explica qué hacer y ofrece la acción para hacerlo, «Nueva orden», en lugar de una tabla vacía (regla 4 de la sección 4.1.7).

![A3 Lista de órdenes sin órdenes: wireframe](../assets/images/fig-34-a3e-ordenes-vacio-wireframe.png)

*Figura 34. A3 Lista de órdenes sin órdenes: wireframe.*

![A3 Lista de órdenes sin órdenes: mockup](../assets/images/fig-35-a3e-ordenes-vacio-mockup.png)

*Figura 35. A3 Lista de órdenes sin órdenes: mockup.*


### 4.5.9 A3 Lista de órdenes en celular

**User stories:** US07, US10.

En celular la tabla se convierte en una lista de tarjetas con el código, el equipo, el cliente y el estado; los filtros pasan a chips que se desplazan de lado y la navegación lateral pasa a una barra inferior con los mismos cuatro destinos (sección 4.2.3).

![A3 Lista de órdenes en celular: wireframe y mockup](../assets/images/fig-36-a3-ordenes-movil.png)

*Figura 36. A3 Lista de órdenes en celular: wireframe y mockup.*


### 4.5.10 A4 Nueva orden, paso 1: cliente y equipo

**User stories:** US05, US06.

El asistente de nueva orden tiene tres pasos con indicador de progreso (sección 4.1.6). Al escribir el teléfono, el sistema busca si el cliente ya existe y completa sus datos (H6). El formulario no tiene ningún campo para la clave o el patrón de desbloqueo del equipo, como exige NF04, y termina con un aviso de privacidad según la Ley 29733.

![A4 Nueva orden, paso 1: cliente y equipo: wireframe](../assets/images/fig-37-a4-1-nueva-orden-1-wireframe.png)

*Figura 37. A4 Nueva orden, paso 1: cliente y equipo: wireframe.*

![A4 Nueva orden, paso 1: cliente y equipo: mockup](../assets/images/fig-38-a4-1-nueva-orden-1-mockup.png)

*Figura 38. A4 Nueva orden, paso 1: cliente y equipo: mockup.*


### 4.5.11 A4 Nueva orden, paso 2: estado de ingreso

**User stories:** US24.

El estado de ingreso se registra con botones «OK / Con daño» por cada parte del equipo, casillas de accesorios y fotos, para que el taller tenga prueba del estado en que recibió el equipo (H5).

![A4 Nueva orden, paso 2: estado de ingreso: wireframe](../assets/images/fig-39-a4-2-nueva-orden-2-wireframe.png)

*Figura 39. A4 Nueva orden, paso 2: estado de ingreso: wireframe.*

![A4 Nueva orden, paso 2: estado de ingreso: mockup](../assets/images/fig-40-a4-2-nueva-orden-2-mockup.png)

*Figura 40. A4 Nueva orden, paso 2: estado de ingreso: mockup.*


### 4.5.12 A4 Nueva orden, paso 3: confirmación

**User stories:** US06.

La confirmación muestra el código de seguimiento, el QR y la confirmación de que el enlace se envió por WhatsApp. Cierra el flujo con tres salidas claras: imprimir, ver la orden o crear otra (regla de cierre de Shneiderman).

![A4 Nueva orden, paso 3: confirmación: wireframe](../assets/images/fig-41-a4-3-nueva-orden-3-wireframe.png)

*Figura 41. A4 Nueva orden, paso 3: confirmación: wireframe.*

![A4 Nueva orden, paso 3: confirmación: mockup](../assets/images/fig-42-a4-3-nueva-orden-3-mockup.png)

*Figura 42. A4 Nueva orden, paso 3: confirmación: mockup.*


### 4.5.13 A5 Detalle de la orden

**User stories:** US08, US09, US10, US11, US27, US28, US33, US37.

El detalle de la orden reúne en tarjetas separadas el estado de ingreso, el diagnóstico, el presupuesto, el cliente, el técnico, el historial y el QR (proximidad y región común). «Registrar entrega» aparece deshabilitado con una explicación de cuándo se habilita, en vez de ocultarse (H1, H5). Regenerar el código y ver la auditoría quedan en el menú de más opciones porque se usan poco (H8).

![A5 Detalle de la orden: wireframe](../assets/images/fig-43-a5-detalle-orden-wireframe.png)

*Figura 43. A5 Detalle de la orden: wireframe.*

![A5 Detalle de la orden: mockup](../assets/images/fig-44-a5-detalle-orden-mockup.png)

*Figura 44. A5 Detalle de la orden: mockup.*


### 4.5.14 A5 Diálogo: cambiar estado

**User stories:** US09.

El diálogo muestra solo los estados a los que se puede pasar desde el actual, según el ciclo de vida de la Figura 9, así que no se puede elegir una transición no permitida (H5). Avisa que el cliente recibirá un mensaje por WhatsApp (H1).

![A5 Diálogo: cambiar estado: wireframe](../assets/images/fig-45-a5-cambiar-estado-wireframe.png)

*Figura 45. A5 Diálogo: cambiar estado: wireframe.*

![A5 Diálogo: cambiar estado: mockup](../assets/images/fig-46-a5-cambiar-estado-mockup.png)

*Figura 46. A5 Diálogo: cambiar estado: mockup.*


### 4.5.15 A5 Diálogo: registrar entrega

**User stories:** US11.

La entrega resume el equipo, el cliente y el total, propone los días de garantía del taller y calcula en el momento la fecha en que vence (H1). La casilla «El cliente revisó el equipo» deja constancia antes de cerrar la orden (H5).

![A5 Diálogo: registrar entrega: wireframe](../assets/images/fig-47-a5-registrar-entrega-wireframe.png)

*Figura 47. A5 Diálogo: registrar entrega: wireframe.*

![A5 Diálogo: registrar entrega: mockup](../assets/images/fig-48-a5-registrar-entrega-mockup.png)

*Figura 48. A5 Diálogo: registrar entrega: mockup.*


### 4.5.16 A5 Diálogo: aprobación presencial

**User stories:** US28.

Para el cliente que responde en el mostrador, el diálogo registra si aprueba o rechaza con su firma en pantalla o con la foto del documento firmado. La nota recuerda que la firma cubre los repuestos alternativos, como exige el art. 23.1 del Código del Consumidor.

![A5 Diálogo: aprobación presencial: wireframe](../assets/images/fig-49-a5-aprobacion-presencial-wireframe.png)

*Figura 49. A5 Diálogo: aprobación presencial: wireframe.*

![A5 Diálogo: aprobación presencial: mockup](../assets/images/fig-50-a5-aprobacion-presencial-mockup.png)

*Figura 50. A5 Diálogo: aprobación presencial: mockup.*


### 4.5.17 A5 Diálogo: regenerar el código

**User stories:** US33.

Regenerar el código es una acción que no se puede deshacer: el código anterior y su QR dejan de funcionar. Por eso pide confirmación, explica la consecuencia y usa el color de error en el botón (H5).

![A5 Diálogo: regenerar el código: wireframe](../assets/images/fig-51-a5-regenerar-codigo-wireframe.png)

*Figura 51. A5 Diálogo: regenerar el código: wireframe.*

![A5 Diálogo: regenerar el código: mockup](../assets/images/fig-52-a5-regenerar-codigo-mockup.png)

*Figura 52. A5 Diálogo: regenerar el código: mockup.*


### 4.5.18 A5 Auditoría de la orden

**User stories:** US37.

La auditoría se abre en un panel lateral sin salir del detalle (H3) y muestra cada acción con fecha, autor, canal e IP, en orden cronológico. Solo la ve el dueño del taller (escenario 2 de US37).

![A5 Auditoría de la orden: wireframe](../assets/images/fig-53-a5-auditoria-wireframe.png)

*Figura 53. A5 Auditoría de la orden: wireframe.*

![A5 Auditoría de la orden: mockup](../assets/images/fig-54-a5-auditoria-mockup.png)

*Figura 54. A5 Auditoría de la orden: mockup.*


### 4.5.19 A5 Orden lista para recoger

**User stories:** US09, US11, US19.

Es el mismo detalle de A5 cuando la reparación terminó. La etiqueta de estado y el historial dicen «Listo para recoger», el presupuesto muestra quién lo aprobó y cuándo, y el botón «Registrar entrega» deja de estar deshabilitado: abre el diálogo de la entrega con los días de garantía (H1, H5). Las acciones de presupuesto se ocultan porque ya no aplican (H8). Esta vista y las tres siguientes se diseñaron directamente en Figma, a partir de los componentes de las pantallas exportadas de Stitch; por eso tienen solo mockup.

![A5 Orden lista para recoger: mockup](../assets/images/fig-55-a5-lista-para-recoger-mockup.png)

*Figura 55. A5 Orden lista para recoger: mockup.*


### 4.5.20 A5 Menú de acciones

**User stories:** US33, US37.

El botón ⋮ del encabezado agrupa las acciones que se usan poco: regenerar el código, ver la auditoría y copiar el enlace de seguimiento. Cada opción explica en una línea qué hace (H6, H10), y las dos primeras abren sus diálogos de confirmación y de auditoría.

![A5 Menú de acciones: mockup](../assets/images/fig-56-a5-menu-acciones-mockup.png)

*Figura 56. A5 Menú de acciones: mockup.*


### 4.5.21 A5 Detalle de la orden en celular

**User stories:** US08, US09, US11.

En celular las tarjetas del detalle se apilan en una columna y las acciones principales quedan en una barra fija abajo, al alcance del pulgar (ley de Fitts), sin tapar el contenido enfocado (WCAG 2.4.11).

![A5 Detalle de la orden en celular: wireframe y mockup](../assets/images/fig-57-a5-detalle-movil.png)

*Figura 57. A5 Detalle de la orden en celular: wireframe y mockup.*


### 4.5.22 A6 Diagnóstico y presupuesto

**User stories:** US12, US13, US26.

El editor de presupuesto muestra a la derecha una vista previa de lo que verá el cliente (H6). Cada repuesto se marca como original o alternativo, y la vigencia viene con 7 días por defecto y una explicación de qué pasa cuando vence (H5).

![A6 Diagnóstico y presupuesto: wireframe](../assets/images/fig-58-a6-diagnostico-presupuesto-wireframe.png)

*Figura 58. A6 Diagnóstico y presupuesto: wireframe.*

![A6 Diagnóstico y presupuesto: mockup](../assets/images/fig-59-a6-diagnostico-presupuesto-mockup.png)

*Figura 59. A6 Diagnóstico y presupuesto: mockup.*


### 4.5.23 A6 Presupuesto vencido

**User stories:** US29.

Cuando el presupuesto vence, la pantalla explica por qué con un aviso y ofrece solo las dos salidas posibles: emitir una nueva versión o enviar la orden a «Por devolver» (H9, ciclo de vida de la sección 3.3).

![A6 Presupuesto vencido: wireframe](../assets/images/fig-60-a6e-presupuesto-vencido-wireframe.png)

*Figura 60. A6 Presupuesto vencido: wireframe.*

![A6 Presupuesto vencido: mockup](../assets/images/fig-61-a6e-presupuesto-vencido-mockup.png)

*Figura 61. A6 Presupuesto vencido: mockup.*


### 4.5.24 A7 Configuración del taller

**User stories:** US23, US25, US31.

La configuración agrupa el perfil del taller y los plazos en pestañas. Cada plazo explica su efecto, por ejemplo que, pasados 30 días y dos avisos sin recojo, el dueño puede confirmar el abandono y la orden pasa a «Abandonado» (H10, US25).

![A7 Configuración del taller: wireframe](../assets/images/fig-62-a7-configuracion-wireframe.png)

*Figura 62. A7 Configuración del taller: wireframe.*

![A7 Configuración del taller: mockup](../assets/images/fig-63-a7-configuracion-mockup.png)

*Figura 63. A7 Configuración del taller: mockup.*


### 4.5.25 A7 Configuración: idioma

**User stories:** US23.

La pestaña de idioma ofrece español e inglés y explica que la elección se guarda para las siguientes visitas (escenario 2 de US23).

![A7 Configuración: idioma: wireframe](../assets/images/fig-64-a7-idioma-wireframe.png)

*Figura 64. A7 Configuración: idioma: wireframe.*

![A7 Configuración: idioma: mockup](../assets/images/fig-65-a7-idioma-mockup.png)

*Figura 65. A7 Configuración: idioma: mockup.*


### 4.5.26 A7 Plazos y avisos

**User stories:** US31, US25.

La segunda pestaña de la configuración reúne los valores por defecto del taller: vigencia del presupuesto (7 días), plazo para recoger (15 días), recordatorio, abandono (30 días y 2 avisos) y garantía (90 días). Cada campo explica qué pasa cuando se cumple el plazo, con las mismas palabras de los estados de la orden (H2, H4).

![A7 Plazos y avisos: mockup](../assets/images/fig-66-a7-plazos-avisos-mockup.png)

*Figura 66. A7 Plazos y avisos: mockup.*


### 4.5.27 A8 Personal

**User stories:** US22.

Al invitar a una persona, cada rol muestra una descripción breve de lo que puede hacer, para elegir sin tener que recordar los permisos (H6). La invitación se abre en un panel lateral sin salir de la lista (H3).

![A8 Personal: wireframe](../assets/images/fig-67-a8-personal-wireframe.png)

*Figura 67. A8 Personal: wireframe.*

![A8 Personal: mockup](../assets/images/fig-68-a8-personal-mockup.png)

*Figura 68. A8 Personal: mockup.*

## 4.6 Aplicación web: cliente

La vista del cliente se diseñó primero para celular, la clase de ventana compacta. Muestra el nombre y el logo del taller, y FixTrack queda en el pie de página («Con la tecnología de FixTrack»), como pide el modelo multi-tenant.

### 4.6.1 C1 Página pública del taller y consulta por código

**User stories:** US16, US32.

La página pública del taller es la única entrada manual del cliente. El campo del código explica dónde encontrarlo y, si el código no existe, el error dice cómo corregirlo (H9, H10). También ofrece escanear el QR (US17).

![C1 Página pública del taller y consulta por código: wireframe y mockup](../assets/images/fig-69-c1-pagina-taller.png)

*Figura 69. C1 Página pública del taller y consulta por código: wireframe y mockup.*


### 4.6.2 C2 Seguimiento de la orden

**User stories:** US16, US17, US19.

El seguimiento muestra el estado actual en dos lugares, el chip y el paso resaltado de la línea de tiempo (H1). Cada estado lleva ícono y texto, no solo color (WCAG 1.4.1). La tarjeta «¿Qué sigue?» dice qué pasa ahora y cómo se le avisará (regla de cierre), y el presupuesto muestra el tipo de repuesto, lo que pidió la persona Lucía. «Ver detalle» abre el presupuesto en solo lectura (ES03).

![C2 Seguimiento de la orden: wireframe y mockup](../assets/images/fig-70-c2-seguimiento.png)

*Figura 70. C2 Seguimiento de la orden: wireframe y mockup.*


### 4.6.3 C2 Presupuesto por responder

**User stories:** US16, US19, US27.

Mientras la orden está en «Esperando aprobación», el seguimiento muestra el total y la vigencia, pero no permite responder: quien solo conoce el código no puede aprobar ni rechazar (ES03). En su lugar explica por qué y ofrece «Reenviarme el enlace», que llega solo al WhatsApp o correo registrado en la orden (H9, US27).

![C2 Presupuesto por responder: wireframe y mockup](../assets/images/fig-71-c2-presupuesto-por-responder.png)

*Figura 71. C2 Presupuesto por responder: wireframe y mockup.*


### 4.6.4 C2 Seguimiento cargando

**User stories:** US16.

Mientras se carga la orden, el cliente ve el esqueleto de la tarjeta y de la línea de tiempo con la misma forma que tendrá la pantalla (H1).

![C2 Seguimiento cargando: wireframe y mockup](../assets/images/fig-72-c2-seguimiento-cargando.png)

*Figura 72. C2 Seguimiento cargando: wireframe y mockup.*


### 4.6.5 C2 Seguimiento: listo para recoger

**User stories:** US19, US25.

Cuando el equipo está listo, el estado se muestra con el color de éxito y la tarjeta «¿Qué sigue?» cambia: indica el horario del taller, la dirección y el plazo para recoger antes de que la orden pase a «Abandonado» (US25).

![C2 Seguimiento: listo para recoger: wireframe y mockup](../assets/images/fig-73-c2-listo-recoger.png)

*Figura 73. C2 Seguimiento: listo para recoger: wireframe y mockup.*


### 4.6.6 C2 Seguimiento: por devolver

**User stories:** US15, US19.

Si el cliente rechazó el presupuesto o el equipo no tiene reparación, la pantalla lo explica sin culpar a nadie, indica que puede recoger el equipo sin reparar y cuánto cuesta el diagnóstico informado (H9, US11).

![C2 Seguimiento: por devolver: wireframe y mockup](../assets/images/fig-74-c2-por-devolver.png)

*Figura 74. C2 Seguimiento: por devolver: wireframe y mockup.*


### 4.6.7 C2 Equipo entregado

**User stories:** US16, US19, US11.

Cierra el ciclo de la orden para el cliente. La línea de tiempo marca «Entregado» como paso actual y termina con la fecha de fin de la garantía, y «¿Qué sigue?» explica qué cubre la garantía y qué hacer si el equipo vuelve a fallar (H1, H10). El botón de cómo llegar ya no aparece.

![C2 Equipo entregado: mockup](../assets/images/fig-75-c2-entregado.png)

*Figura 75. C2 Equipo entregado: mockup.*


### 4.6.8 C3 Aprobar presupuesto

**User stories:** US14.

El presupuesto muestra el diagnóstico, el detalle con el tipo de repuesto, el tiempo estimado, la garantía y la fecha de vencimiento. «Aprobar presupuesto» es la acción principal y «Rechazar» queda debajo, separada y con menor peso (ley de Fitts). A esta pantalla se llega únicamente desde el enlace de un solo uso del aviso, nunca desde el código o el QR (ES03).

![C3 Aprobar presupuesto: wireframe y mockup](../assets/images/fig-76-c3-aprobar-presupuesto.png)

*Figura 76. C3 Aprobar presupuesto: wireframe y mockup.*


### 4.6.9 C3 Confirmación del rechazo

**User stories:** US15.

Rechazar pide confirmación y explica la consecuencia: el equipo se devuelve sin reparar (H5). El botón destructivo usa el color de error y hay una salida para volver (H3).

![C3 Confirmación del rechazo: wireframe y mockup](../assets/images/fig-77-c3b-rechazo.png)

*Figura 77. C3 Confirmación del rechazo: wireframe y mockup.*


### 4.6.10 C3 Presupuesto aprobado

**User stories:** US14.

La confirmación de la aprobación cierra el flujo: dice qué pasó y cómo se avisará cuando el equipo esté listo (regla de cierre).

![C3 Presupuesto aprobado: wireframe y mockup](../assets/images/fig-78-c3c-aprobado.png)

*Figura 78. C3 Presupuesto aprobado: wireframe y mockup.*


### 4.6.11 C3 Presupuesto en solo lectura

**User stories:** US14, US16.

Es el detalle que se abre desde el seguimiento cuando el presupuesto ya fue respondido. Muestra el diagnóstico, los ítems, el total y la fecha de la respuesta, sin botones de aprobar ni rechazar (H5, ES03).

![C3 Presupuesto en solo lectura: wireframe y mockup](../assets/images/fig-79-c3-solo-lectura.png)

*Figura 79. C3 Presupuesto en solo lectura: wireframe y mockup.*


### 4.6.12 C4 Crear cuenta de cliente

**User stories:** US34.

La cuenta es opcional. La pantalla explica para qué sirve, muestra el requisito de la contraseña antes de escribirla, al menos 15 caracteres como pide NF03 (H5) y pide aceptar la política de privacidad según la Ley 29733.

![C4 Crear cuenta de cliente: wireframe y mockup](../assets/images/fig-80-c4a-crear-cuenta.png)

*Figura 80. C4 Crear cuenta de cliente: wireframe y mockup.*


### 4.6.13 C4 Mis reparaciones

**User stories:** US35, US36.

«Mis reparaciones» reúne las órdenes del cliente de distintos talleres, cada una con su estado. Para agregar una orden basta con su código (US36).

![C4 Mis reparaciones: wireframe y mockup](../assets/images/fig-81-c4b-mis-reparaciones.png)

*Figura 81. C4 Mis reparaciones: wireframe y mockup.*


### 4.6.14 N1 Aviso por WhatsApp

**User stories:** US30.

Los avisos de WhatsApp usan un tono corto y amable y llevan siempre el enlace a la pantalla que corresponde, para que el cliente no tenga que buscar nada (H6).

![N1 Aviso por WhatsApp: wireframe y mockup](../assets/images/fig-82-n1a-aviso-whatsapp.png)

*Figura 82. N1 Aviso por WhatsApp: wireframe y mockup.*


### 4.6.15 N1 Aviso por correo

**User stories:** US18.

El correo repite el estado con el mismo chip y el mismo nombre que la aplicación (H4) y ofrece dejar de recibir avisos.

![N1 Aviso por correo: wireframe y mockup](../assets/images/fig-83-n1b-aviso-correo.png)

*Figura 83. N1 Aviso por correo: wireframe y mockup.*

## 4.7 Flujos de usuario y prototipo

Los *user flows* (flujos de usuario) muestran el recorrido de pantallas que sigue cada persona para cumplir su tarea principal. La Figura 84 es el flujo del taller para registrar una orden y enviar el presupuesto, y la Figura 85 el del cliente para seguir su reparación y aprobar el presupuesto.

```mermaid
flowchart LR
    A2["A2 Inicio de sesión"] --> A3["A3 Órdenes"]
    A3 --> A41["A4 Paso 1: cliente y equipo"]
    A41 --> A42["A4 Paso 2: estado de ingreso"]
    A42 --> A43["A4 Paso 3: confirmación"]
    A43 -->|"WhatsApp con enlace"| N1["N1 Aviso al cliente"]
    A43 --> A5["A5 Detalle de la orden"]
    A5 --> A6["A6 Diagnóstico y presupuesto"]
    A6 -->|"Enviar por WhatsApp"| N1
    A6 -.->|"vence sin respuesta"| A6E["A6 Presupuesto vencido"]
```

*Figura 84. Flujo del taller: registrar una orden y enviar el presupuesto.*

```mermaid
flowchart LR
    N1["N1 Aviso por WhatsApp o correo"] -->|"enlace de aprobación"| C3["C3 Presupuesto"]
    N1 -->|"enlace de seguimiento"| C2["C2 Seguimiento"]
    QR["QR del comprobante"] --> C2
    C1["C1 Página del taller: código"] --> C2
    C3 -->|"Aprobar"| C3C["C3 Presupuesto aprobado"]
    C3 -->|"Rechazar"| C3B["C3 Confirmar rechazo"]
    C3C --> C2
    C2 -->|"ya respondido"| C3D["C3 Solo lectura"]
    C2 -->|"por responder"| R["Reenviarme el enlace"]
    R --> N1
    C2 -.->|"opcional"| C4["C4 Mis reparaciones"]
```

*Figura 85. Flujo del cliente: seguir la reparación y aprobar el presupuesto.*

El presupuesto solo se puede aprobar o rechazar desde el enlace del aviso. Con el código o el QR se ve el estado, y si el presupuesto sigue pendiente se puede pedir que el enlace se reenvíe al contacto registrado (ES03, US27).

El cliente llega a su pantalla en un solo toque desde el aviso, sin crear cuenta ni escribir el código (hipótesis H5 del capítulo 2). El taller registra una orden completa en tres pasos.

**Prototipo navegable.** Un *user flow* es el diagrama de los pasos; el **prototipo navegable** (o *clickable prototype*) es la simulación que se puede tocar y que se comporta como la aplicación. El de FixTrack se construyó con el HTML de los mockups: cada botón de los dos flujos lleva a la pantalla siguiente, al igual que los diálogos de A5, la recuperación de la contraseña y el segundo paso del registro, y al tocar fuera de un elemento interactivo se resaltan las zonas que se pueden tocar. Las pantallas del cliente se ven en un marco de celular y las del taller en uno de escritorio. Se abre desde cualquier navegador, sin instalar nada ni crear una cuenta, y es el material para las pruebas de usabilidad que validan las hipótesis H1 a H8 (sección 2.2).

Enlace del prototipo: https://claude.ai/artifact/JWfpM3N5s7rmFDCw4J33ru

Los 44 mockups también están en Figma como capas editables, para seguir diseñando sobre ellos en los próximos sprints. Están ordenados en tres secciones (Landing, App del taller y Vistas del cliente) y conectados en siete flujos navegables: cuatro del cliente (aviso por WhatsApp, aviso por correo, consulta por código y equipo entregado), uno del taller desde la landing hasta la entrega y dos del taller en celular. Los botones que en la app real abren otra aplicación (mapas, llamada, WhatsApp) o que no tienen pantalla propia (imprimir, descargar, invitar) muestran un aviso que lo explica. Las pantallas de carga pasan solas a la siguiente después de un segundo. Enlace: https://www.figma.com/design/H65AQvu2edymNFGMKAOtxV

## 4.8 Evaluación heurística

Cada pantalla se revisó contra los principios de la sección 4.1, primero en el wireframe y después en el mockup. Cada problema se calificó con la escala de severidad de Nielsen: 0 (no es un problema), 1 (cosmético), 2 (menor), 3 (mayor) y 4 (catastrófico). Los de severidad 3 y 4 se corrigieron antes de cerrar el capítulo; en esta revisión también se corrigieron los de severidad 1 y 2. Los problemas 1 a 11 salieron de la revisión contra la sección 4.1, los 12 a 14 de la revisión del autor sobre los mockups y los 15 a 17 de la revisión de las pantallas de estados y celular contra el capítulo 3, y el 18 de una revisión externa del prototipo.

| # | Pantalla | Problema encontrado | Principio | Sev. | Corrección |
|---|---|---|---|---|---|
| 1 | C2 | El presupuesto no decía si el repuesto era original o alternativo | H2, persona Lucía | 2 | Se agregó «Repuesto: Original» |
| 2 | C2 | El texto de los pasos futuros de la línea de tiempo tenía poco contraste | WCAG 1.4.3 | 2 | Texto más oscuro; los pasos futuros se distinguen por el ícono de contorno |
| 3 | C2 | No había forma de cambiar el idioma | US23, H4 | 1 | Selector ES \| EN en la barra superior |
| 4 | A5 | El menú de más opciones abierto tapaba la lista del estado de ingreso | H8 | 1 | El menú se muestra cerrado |
| 5 | A3–A8 | El menú lateral tenía un destino «Clientes» sin pantalla ni user story | H4, trazabilidad | 2 | Se quitó; el menú queda con cuatro destinos |
| 6 | A1, A7, C1 | La dirección del taller era distinta en cada pantalla | H4 | 1 | Una sola dirección en todas |
| 7 | A1, A2 | Faltaba el selector de idioma | US23 | 1 | Selector ES \| EN arriba a la derecha |
| 8 | A6 | «Mano de obra» se cortaba en la columna Tipo | H8 | 1 | Columna más ancha |
| 9 | A3 | El chip «En reparación» estaba relleno y parecía un filtro seleccionado | H4 | 1 | Todos los chips con el mismo estilo |
| 10 | A4 paso 1 | Preguntaba por la contraseña o el patrón del equipo, y NF04 prohíbe cualquier campo para esos datos | NF04, seguridad | 3 | Se quitó la pregunta y se agregó un aviso de privacidad (Ley 29733) |
| 11 | C4 crear cuenta | La ayuda de la contraseña pedía 8 caracteres con letras y números, contra la regla de 15 caracteres como mínimo y sin reglas de composición | NF03, US20 (NIST SP 800-63B-4) | 3 | «Usa al menos 15 caracteres. Puede ser una frase fácil de recordar» |
| 12 | L1, L1 en celular, A1, A2, C4 crear cuenta | Usaban un ícono de llave y un monograma «FT» en lugar del logo aprobado | H4, identidad de marca | 2 | Se insertó el logo real en sus versiones clara y oscura |
| 13 | L1 | Los íconos de los beneficios iban dentro de recuadros que no aportaban información | H8 | 1 | Íconos de línea sin recuadro |
| 14 | L1, A1, A2 (todas sus variantes) | La imagen del panel eran rectángulos y barras de relleno que no mostraban el producto que prometía el título | H2, H8 | 2 | Capturas reales de A3 y C2 dentro de los marcos de laptop y celular |
| 15 | C2 por devolver | La línea de tiempo terminaba en «Entregado», aunque el equipo se devuelve sin reparar | H2, ciclo de vida (Figura 9) | 2 | El último paso se llama «Devuelto sin reparar» |
| 16 | C2 listo para recoger | Decía «Tienes 30 días para recogerlo», pero US25 da 15 días por defecto; los 30 días son el plazo antes del abandono | H2, US25 | 2 | «Tienes 15 días para recogerlo» en C2 listo y en C2 por devolver, y el horario con el mismo formato de C1 y A7 |
| 17 | A3 y A5 en celular | En la captura, la barra inferior y el botón «Nueva orden» quedaban a media página y tapaban contenido | WCAG 2.4.11 | 1 | Captura con la ventana del alto de la página, como en un celular |
| 18 | C2, C3 y landing | Desde el código o el QR se llegaba al presupuesto con «Aprobar» activo, y la landing decía que el QR servía para aprobar | H5, ES03 | 4 | C2 abre el presupuesto en solo lectura u ofrece reenviar el enlace; solo el enlace del aviso permite responder |

*Tabla 4.6. Problemas encontrados en la evaluación heurística y su corrección.*

**Contraste de los mockups.** Además de la revisión visual, se midió por código el contraste de cada texto de los 40 mockups hechos en HTML contra su fondo, con la fórmula de WCAG. Todos los textos cumplen 4.5:1 (o 3:1 si son grandes). Las únicas excepciones son el separador decorativo del selector «ES | EN», una flecha de paginación deshabilitada y las horas y el enlace de los mensajes en la imitación de WhatsApp (N1), que reproduce la interfaz de esa aplicación; WCAG no exige contraste a elementos decorativos ni deshabilitados.

**Limitación.** NN/g recomienda que la evaluación heurística la hagan varios evaluadores por separado, porque uno solo pasa por alto problemas (S57). Esta revisión la hicieron el autor y la IA que lo asiste, así que se complementa con las pruebas de usabilidad del prototipo (sección 4.7).
