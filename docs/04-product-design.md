# Capítulo 4. Product Design

Este capítulo muestra cómo se ve y cómo se usa FixTrack. Primero define los principios y estándares que guían el diseño; después presenta la guía de estilo, la arquitectura de la información, las pantallas y el prototipo. Cada pantalla indica qué user stories del capítulo 3 cubre.

## 4.1 Principios de diseño y estándares aplicados

El diseño de FixTrack sigue los estándares y principios de la Tabla 4.1. Las secciones 4.1.1 a 4.1.8 explican cómo se aplica cada uno, y la sección 4.8 registra la evaluación de las pantallas contra ellos.

| Estándar o principio | Autor o fuente | Para qué se usa en FixTrack |
|---|---|---|
| 10 heurísticas de usabilidad | Jakob Nielsen, Nielsen Norman Group (S57) | Base del diseño y de la evaluación heurística |
| 8 reglas de oro del diseño de interfaces | Ben Shneiderman (S58) | Complementa a Nielsen en usabilidad universal, cierre de diálogos y control del usuario |
| Leyes de UX | Jon Yablonski, *Laws of UX* (S59) | Decisiones de tamaño, cantidad de opciones, agrupación y tiempos de respuesta |
| WCAG 2.2, nivel AA | W3C (S60) | Accesibilidad; es el requisito NF01 |
| Material Design 3 | Google (S61) | Sistema de diseño: color, grilla, componentes y tamaños táctiles |
| Buenas prácticas de formularios | web.dev de Google y guías de accesibilidad (S62) | Registro de órdenes, presupuestos y datos del cliente |
| Patrones de lectura | Nielsen Norman Group (S63) | Ubicar lo más importante donde la vista llega primero |
| Reglas del proyecto | Capítulos 2 y 3 de este informe | Trazabilidad, lenguaje ubicuo y contexto de los usuarios |

*Tabla 4.1. Estándares y principios de diseño aplicados.*

### 4.1.1 Heurísticas de usabilidad de Nielsen

Las diez heurísticas de Nielsen son pautas generales, basadas en cómo las personas perciben y procesan la información, que NN/g recomienda para diseñar y evaluar interfaces (S57).

| # | Heurística | Aplicación en FixTrack |
|---|---|---|
| H1 | Visibilidad del estado del sistema | El estado de la orden se muestra siempre como una línea de tiempo con los estados de la Figura 9. Cada acción confirma su resultado («Presupuesto enviado por WhatsApp») y las esperas muestran un indicador de carga. |
| H2 | Coincidencia con el mundo real | Los textos usan el lenguaje ubicuo de la sección 3.2 y palabras del cliente: «presupuesto», «listo para recoger», «repuesto original». Sin jerga técnica ni términos en inglés en la vista del cliente. |
| H3 | Control y libertad del usuario | Todo flujo tiene «Cancelar» y todo modal una salida visible. Después de cambiar un estado, un aviso permite cancelarlo durante 5 segundos; el cambio se envía al sistema cuando ese tiempo termina, porque el historial no se edita (Figura 9) y el aviso al cliente ya habría salido. |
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
- **Tamaño de objetivo (criterio 2.5.8).** Todo elemento que se toca o se hace clic mide al menos 24 × 24 píxeles. FixTrack usa 48 × 48, el tamaño de Material Design (sección 4.1.5), en los botones principales, y al menos 44 × 44 en filtros, enlaces del pie y botones de ícono.
- **Foco no tapado (criterio 2.4.11).** El elemento que recibe el foco del teclado nunca queda oculto detrás de barras fijas, como el encabezado o una barra inferior.
- **Movimientos de arrastre (criterio 2.5.7).** Lo que se hace arrastrando también se puede hacer con un clic. Si el tablero de órdenes permite arrastrar tarjetas entre estados, cada tarjeta tiene también la opción «Mover a…».
- **El color no es el único indicador.** Cada estado de la orden y del presupuesto lleva ícono y texto, además de color.
- **Foco visible y textos alternativos** en todos los elementos interactivos e imágenes.

### 4.1.5 Sistema de diseño: Material Design 3

FixTrack usa Material Design 3 (S61) con la paleta del proyecto (sección 4.2):

- **Roles de color.** Los colores se asignan por función (*primary*, *secondary*, *surface*, *error*, etc.) y no por pantalla, para mantener la consistencia (H4).
- **Grilla de 8 dp.** Los márgenes, espaciados y tamaños son múltiplos de 8 dp; los ajustes finos, de 4 dp. Un dp (*density-independent pixel*) es una unidad que mide lo mismo físicamente en cualquier pantalla.
- **Objetivos táctiles de 48 × 48 dp** en las acciones principales, con al menos 8 dp de separación entre ellos.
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

1. **Trazabilidad.** Cada pantalla indica qué user stories cubre, y ninguna story funcional queda sin pantalla. La Tabla 4.9 muestra en qué secciones se cubre cada una.
2. **Lenguaje ubicuo.** Los textos de la interfaz usan los términos de la sección 3.2.
3. **El cliente primero en celular.** El cliente llega desde un WhatsApp o un QR (Figuras 3 y 5), así que su vista se diseña primero para celular.
4. **Cinco estados por pantalla.** Cada pantalla se diseña en su estado normal, vacío, de carga, de error y de éxito, no solo en el ideal.
5. **Dos idiomas.** Los textos dejan espacio para el español y el inglés (US04, US23).
6. **Datos ficticios.** Los mockups no usan nombres, teléfonos ni equipos de personas reales.
7. **Multi-tenant.** La vista del cliente muestra el nombre y el logo del taller; la marca FixTrack queda en segundo plano. WhatsApp es la excepción: el remitente es el número de FixTrack, así que cada mensaje nombra al taller en el texto (sección 4.6.21).

### 4.1.8 Patrones de lectura

Las personas recorren una página antes de leerla. Por eso, lo más importante de cada pantalla va donde la vista llega primero. La portada de la landing sigue un recorrido en Z, una convención para páginas con poco texto: la vista cruza de izquierda a derecha, baja en diagonal y vuelve a cruzar. Las pantallas de trabajo del taller tienen en cuenta el patrón F, observado en estudios de seguimiento ocular (S63): la vista barre la parte de arriba y después baja por la izquierda. El patrón F no es una meta, sino la forma en que se lee con prisa, y puede hacer que se pasen por alto datos. Por eso, el dato que identifica cada orden va arriba o a la izquierda, y los títulos de sección permiten encontrar un tema sin leer todo.

| Pantalla | Recorrido | Aplicación en FixTrack |
|---|---|---|
| L1, portada en escritorio | Z | Logo y «Registrar mi taller» en la línea superior; título y botón principal a la izquierda; celular con los avisos a la derecha. |
| L1, resto de la página | Por capas (de título en título) | Cada sección empieza con un título que dice de qué trata. |
| A3, lista de órdenes | F | Título y filtros arriba; el código y el equipo ocupan las primeras columnas. |
| A5, detalle de la orden | F | Equipo, código y estado en la primera línea; los títulos de cada bloque van a la izquierda de su tarjeta. |

*Tabla 4.4. Patrones de lectura considerados en las pantallas principales.*

## 4.2 Guía de estilo

La guía de estilo se guarda como `design/DESIGN.md` en el repositorio fixtrack-docs. Nació como el sistema de diseño que se cargó en Stitch y se actualiza con cada cambio, así que los mockups y el código usan los mismos valores.

### 4.2.1 Paleta de color

La paleta «Taller confiable» se generó con la herramienta de color de Material 3 a partir de dos colores semilla: turquesa `#2DD4BF` (primario) y ámbar `#F59E0B` (terciario). Se usa la regla 60-30-10: 60 % de superficies neutras, 30 % de neutros secundarios y 10 % de color de marca. La landing y la aplicación comparten la misma paleta y tienen los dos modos (US40): siguen el que tenga el equipo del usuario, y él puede cambiarlo. El modo oscuro es gris con muy poco verde, porque el color debe reservarse para los estados y la acción principal (H8).

| Rol | Modo claro | Modo oscuro | Uso |
|---|---|---|---|
| primary / on-primary | `#006B5F` / `#FFFFFF` | `#7FD8CA` / `#0B2F2A` | Botón principal, enlaces, foco |
| primary-container | `#2DD4BF` | `#294640` | Paso actual, ítem activo del menú, resaltes |
| secondary | `#4A635E` | `#B9C1BE` | Acciones y textos secundarios |
| tertiary-container | `#FFAD3A` | `#FFAD3A` | Acentos de marca (ámbar) |
| error / on-error | `#BA1A1A` / `#FFFFFF` | `#F2B8B0` / `#5A1512` | Errores y acciones destructivas |
| surface / on-surface | `#F4FBF8` / `#171D1B` | `#121514` / `#E3E7E5` | Fondo y texto principal |
| surface-container-low | `#EFF5F2` | `#1C201F` | Tarjetas |
| outline | `#6C7A76` | `#8A9390` | Bordes de campos y botones *outlined* |
| success-container | `#64FCBF` / `#002114` | `#2B3A33` / `#9FE3BF` | Aprobado, Listo para recoger |
| warning-container | `#FFDF9F` / `#261A00` | `#3B3424` / `#EBD3A0` | Pendiente, Esperando aprobación |

*Tabla 4.5. Roles de color de la paleta Material 3 de FixTrack.*

**Contraste (WCAG 1.4.3).** El texto principal sobre la superficie llega a 16.3:1 en modo claro y a 14.7:1 en modo oscuro; el texto del botón principal, a 6.4:1 y 8.6:1. El turquesa `#2DD4BF` no alcanza el contraste mínimo como fondo de un botón con texto blanco, por eso en modo claro el botón principal usa `#006B5F` y el turquesa queda solo para contenedores y resaltes.

### 4.2.2 Tipografía

| Estilo | Tamaño / interlineado | Uso |
|---|---|---|
| Display | 56 / 62 y 38 / 44 | Título de la portada de la landing, en escritorio y en celular |
| Headline | 28 / 36 y 24 / 32 | Títulos de página |
| Title | 22 / 28 y 16 / 24 seminegrita | Títulos de tarjetas |
| Body | 16 / 24 y 14 / 20 | Texto general |
| Label | 14 / 20 y 12 / 16 medio | Botones, chips, etiquetas de campos |

*Tabla 4.6. Escala tipográfica.*

Toda la interfaz usa **Inter**, una fuente libre de Google Fonts pensada para pantallas, con números tabulares para alinear precios y fechas. Los códigos de seguimiento (por ejemplo `7K2M-9QXA-C4RB1`) usan **JetBrains Mono**, una fuente monoespaciada que evita confundir caracteres parecidos. Además, los códigos no usan las letras I, L, O ni U.

### 4.2.3 Espaciado, forma y componentes

- **Grilla de 8 dp** con ajustes de 4 dp; márgenes de 16 px en celular y 24 px en escritorio; ancho máximo del contenido de 1200 px.
- **Radios:** 12 px en tarjetas, 8 px en campos y chips, botones en forma de píldora.
- **Elevación:** superficies planas con contenedores tonales; solo los diálogos, los menús y las tarjetas de la landing y de las pantallas de entrada llevan sombra.
- **Landing y pantallas de entrada (L1, A1 y A2):** comparten el mismo estilo para que el paso de una a otra no se note (H4): vidrio acanalado, tarjetas de bordes amplios y sombra suave, y campos y botones más altos. En A1 y A2, la mitad izquierda es el panel de marca, con un fondo claro de vidrio acanalado (un vidrio con surcos verticales que parte la luz en franjas) que se funde con el blanco del lado derecho, donde está el formulario en una tarjeta de 28 px de radio. Sus campos miden 52 px de alto con 12 px de radio, y sus títulos llegan a 32 / 40 y 40 / 48. En la landing, el vidrio va detrás del celular de la portada, en la caja del video y en el cierre. No se usa dentro de la aplicación, donde competiría con los datos de las órdenes (H8).
- **Selector de modo:** un ícono de luna (pasa a oscuro) o de sol (pasa a claro) junto al selector de idioma. El código QR conserva su fondo blanco en modo oscuro, porque algunas cámaras no leen un QR invertido.
- **Botones:** *filled* para la acción principal (uno por pantalla), *outlined* para la secundaria y *text* para la terciaria. Las acciones destructivas usan el color de error y se separan de la principal.
- **Chips de estado:** cada estado de la orden y del presupuesto tiene ícono, texto y color (sección 4.1.4).
- **Línea de tiempo** vertical para el historial de la orden, **snackbars** para las confirmaciones y **diálogos** para las acciones con consecuencias.
- **Íconos:** de línea (Material Symbols, estilo *outlined*), sin recuadro de fondo, en el color primario o en el del texto.
- **Navegación:** en la aplicación del taller, un *navigation rail* (barra lateral de íconos con texto) en escritorio y una barra inferior en celular; en la vista del cliente, una barra superior con el nombre y el logo del taller.

**Logo.** Se usa el logo aprobado de FixTrack (concepto «F de rutas»): la versión para fondo oscuro en el modo oscuro, y la versión para fondo claro en el modo claro. En la vista del cliente aparece el logo del taller, y FixTrack solo en el pie de página.

**Movimiento.** Los mockups muestran el estado de reposo de cada pantalla; las animaciones se construyen en la implementación con estas reglas: duran entre 150 y 300 ms, sirven para orientar (un paso que se completa, un aviso que entra, un panel que se abre) y no para decorar, y se desactivan si el usuario activó «reducir movimiento» en su sistema operativo (la preferencia `prefers-reduced-motion` del navegador). La portada de la landing es la única secuencia más larga: el celular pasa por tres estados de una orden (esperando aprobación, en reparación y listo para recoger) y aparecen los avisos. Se reproduce una sola vez y termina antes de los 5 segundos, así que no necesita un botón de pausa (WCAG 2.2.2). Con «reducir movimiento» se muestra directo el estado final.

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
    A2 -->|"¿Eres cliente?"| C4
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
    L1 -->|"Sigue tu reparación"| C2
    C1 --> C2
    C2 --> C3R
    C2 --> C4
```

*Figura 16. Mapa de pantallas de FixTrack.*

**Navegación del taller.** El *navigation rail* tiene cuatro destinos: Órdenes, Nueva orden, Configuración y Personal, menos de siete opciones, como pide la ley de Miller. La búsqueda por código, cliente o teléfono está siempre en la barra superior (H7). El detalle de la orden y el editor de presupuesto se abren desde la lista de órdenes y muestran una ruta de navegación (*breadcrumb*: «Órdenes / 7K2M-9QXA-C4RB1»). El nombre de la persona, en la barra superior, abre el menú de su cuenta: idioma y apariencia, cambiar la contraseña y cerrar sesión.

**Navegación del cliente.** El cliente no navega por un menú: llega directo a la pantalla que necesita desde el enlace del WhatsApp, el correo o el QR (H6). Si solo tiene el código de seguimiento, puede escribirlo en la landing (L1) o en la página pública del taller (C1).

**Etiquetado.** Todas las etiquetas usan el lenguaje ubicuo (sección 3.2): «Orden», «Presupuesto», «Diagnóstico», «Listo para recoger». Los estados se llaman igual en la aplicación del taller, en la vista del cliente y en los avisos.

## 4.4 Landing page

Cada pantalla se diseñó primero como *wireframe* (boceto en escala de grises que solo define la estructura) y después como *mockup* (versión final con la paleta, la tipografía y los componentes de la sección 4.2). El archivo de Figma enlazado en la sección 4.7 es la versión de referencia del diseño. Las primeras pantallas se generaron en Stitch, la herramienta de diseño con IA de Google, a partir del archivo `design/DESIGN.md`; se corrigieron en HTML (logo real, capturas del producto y los hallazgos de la sección 4.8) y se pasaron a Figma. Ese HTML está en `design/screens/` del repositorio, agrupado en `landing/`, `shop/` (taller) y `customer/` (cliente), con una carpeta por pantalla que reúne su wireframe, su mockup y, si lo tiene, su modo oscuro. Al lado está la exportación original (`design/stitch-export.zip`).

La regla de los cinco estados (sección 4.1.7) se aplicó a las pantallas principales: carga (A3 y C2), vacío (A3), error (A2 y C1) y éxito (A4 paso 3 y C3 aprobado). Las demás pantallas reutilizan los mismos patrones (filas de esqueleto, mensaje vacío con una acción, error junto al campo y confirmación con el siguiente paso), así que no se dibujaron una por una. También se diseñaron los diálogos y el menú de A5, el detalle de la orden y el seguimiento del cliente en sus distintos estados, de modo que el ciclo de vida de la Figura 9 se puede recorrer completo en el prototipo. Las pantallas que más se usan en celular (la landing, la lista de órdenes, el registro de una orden y su detalle) tienen además su versión para la clase de ventana compacta. En total son 75 pantallas.

### 4.4.1 L1 Landing page

**User stories:** US01, US02, US03, US04, US40.

El *hero* (la primera sección visible) presenta la propuesta de valor con una sola acción principal, «Registrar mi taller gratis» (H8), y un celular que muestra en pocos segundos cómo avanza una orden hasta «Listo para recoger». Debajo, la caja «Mira FixTrack en acción» contiene el video de demostración, que empieza solo cuando el visitante lo toca, para no distraer ni gastar sus datos (H3). Las pestañas «Para talleres» y «Para clientes» muestran los beneficios de cada segmento sin mezclarlos (US02, ley de Hick). La sección «Cómo funciona» resume el proceso en tres pasos, y el encabezado tiene el selector ES | EN (US04) y el de modo claro u oscuro (US40). Para mostrar «un panel claro para tu equipo y una vista simple para tu cliente», la laptop y el celular contienen capturas reales de los mockups A3 y C2 en lugar de rectángulos de relleno (H2). El recuadro «Sigue tu reparación» está en el *hero* y en el menú: quien ya tiene un código lo escribe ahí y llega a su seguimiento (escenario 2 de US03).

![L1 Landing page: wireframe](../assets/images/fig-17-l1-landing-wireframe.png)

*Figura 17. L1 Landing page: wireframe.*

![L1 Landing page: mockup](../assets/images/fig-18-l1-landing-mockup.png)

*Figura 18. L1 Landing page: mockup.*


### 4.4.2 L1 Landing page en celular

**User stories:** US01, US02, US03, US04, US40.

En celular la landing apila las secciones en una sola columna, el menú pasa a un botón de hamburguesa y la acción principal «Registrar mi taller gratis» queda arriba, al alcance del pulgar (ley de Fitts). Muchos visitantes llegan desde el teléfono, así que esta versión pesa tanto como la de escritorio. El recuadro «Sigue tu reparación» va justo debajo de la acción principal.

![L1 Landing page en celular: wireframe y mockup](../assets/images/fig-19-l1-landing-movil.png)

*Figura 19. L1 Landing page en celular: wireframe y mockup.*

## 4.5 Aplicación web: taller

La aplicación del taller se diseñó para escritorio, la clase de ventana expandida de Material 3. Todas las pantallas comparten el *navigation rail* con cuatro destinos, la búsqueda en la barra superior, el selector de idioma (US23) y el de modo claro u oscuro (US40).

### 4.5.1 A1 Registro del taller

**User stories:** US20.

El panel izquierdo de A1 y A2 lleva el logo de FixTrack y un celular con el seguimiento del cliente (C2), que muestra lo que el taller va a ofrecer. A su lado, dos avisos muestran cómo avanza la orden: «Presupuesto aprobado» y «Listo para recoger». El panel es solo de apoyo: no tiene botones ni datos que el usuario necesite para registrarse. El registro del taller se divide en dos pasos («Taller» y «Tu cuenta») para no mostrar todos los campos a la vez (ley de Hick). La dirección de la página pública (`fixtrack.pe/taller-electro-lima`) confirma en el momento si está disponible (H1).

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

**User stories:** US03, US21.

El error de inicio de sesión aparece junto al campo, en lenguaje simple y con la forma de corregirlo (H9). No dice cuál de los dos datos falló, para no revelar qué correos están registrados, como pide el escenario 2 de US21. Debajo del botón, un recuadro lleva a los clientes a su propio inicio de sesión (sección 4.6.25), porque esta pantalla es solo para el personal del taller (escenario 3 de US03).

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

La lista de órdenes es la pantalla de inicio del taller. Los chips de filtro muestran cuántas órdenes hay en cada estado, por ejemplo «Esperando aprobación (2)» (H1), y las órdenes sin técnico ofrecen «Asignar» en la misma fila (H7).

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

En celular la tabla se convierte en una lista de tarjetas con el código, el equipo, el cliente y el estado; los filtros pasan a chips que se desplazan de lado y la navegación lateral pasa a una barra inferior con los mismos cuatro destinos (sección 4.2.3). «Nueva orden» abre el asistente en su versión para celular.

![A3 Lista de órdenes en celular: wireframe y mockup](../assets/images/fig-36-a3-ordenes-movil.png)

*Figura 36. A3 Lista de órdenes en celular: wireframe y mockup.*


### 4.5.10 A4 Nueva orden, paso 1: cliente y equipo

**User stories:** US05, US06, NF04.

El asistente de nueva orden tiene tres pasos con indicador de progreso (sección 4.1.6). Al escribir el teléfono, el sistema busca si el cliente ya existe y completa sus datos (H6). El costo de diagnóstico se registra desde el inicio, con la opción de no cobrarlo aparte si el cliente aprueba la reparación, para que no haya sorpresas al final (H5). La sección «Privacidad y avisos» muestra el texto que se le lee al cliente (responsable, finalidad, plazo de conservación y derechos según la Ley 29733) y separa dos casillas: haber informado al cliente y su aceptación de recibir avisos por WhatsApp, que es opcional. El formulario no tiene ningún campo para la clave o el patrón de desbloqueo del equipo, como exige NF04.

![A4 Nueva orden, paso 1: cliente y equipo: wireframe](../assets/images/fig-37-a4-1-nueva-orden-1-wireframe.png)

*Figura 37. A4 Nueva orden, paso 1: cliente y equipo: wireframe.*

![A4 Nueva orden, paso 1: cliente y equipo: mockup](../assets/images/fig-38-a4-1-nueva-orden-1-mockup.png)

*Figura 38. A4 Nueva orden, paso 1: cliente y equipo: mockup.*


### 4.5.11 A4 Nueva orden, paso 2: estado de ingreso

**User stories:** US24.

El estado de ingreso se registra con botones «OK / Con daño» por cada parte del equipo, casillas de accesorios y hasta seis fotos, para que el taller tenga prueba del estado en que recibió el equipo (H5).

![A4 Nueva orden, paso 2: estado de ingreso: wireframe](../assets/images/fig-39-a4-2-nueva-orden-2-wireframe.png)

*Figura 39. A4 Nueva orden, paso 2: estado de ingreso: wireframe.*

![A4 Nueva orden, paso 2: estado de ingreso: mockup](../assets/images/fig-40-a4-2-nueva-orden-2-mockup.png)

*Figura 40. A4 Nueva orden, paso 2: estado de ingreso: mockup.*


### 4.5.12 A4 Nueva orden, paso 3: confirmación

**User stories:** US06.

La confirmación muestra el código de seguimiento, el QR y la confirmación de que el enlace se envió por WhatsApp. Cierra el flujo con tres salidas claras: imprimir, ver la orden o crear otra (regla de cierre de Shneiderman). «Ver orden» abre la orden recién creada, en «Recibido».

![A4 Nueva orden, paso 3: confirmación: wireframe](../assets/images/fig-41-a4-3-nueva-orden-3-wireframe.png)

*Figura 41. A4 Nueva orden, paso 3: confirmación: wireframe.*

![A4 Nueva orden, paso 3: confirmación: mockup](../assets/images/fig-42-a4-3-nueva-orden-3-mockup.png)

*Figura 42. A4 Nueva orden, paso 3: confirmación: mockup.*


### 4.5.13 A4 Nueva orden en celular, paso 1: cliente y equipo

**User stories:** US05, US06, NF04.

El recepcionista puede registrar el equipo desde el celular, de pie en el mostrador. Los campos van en una sola columna, el progreso se muestra como «Paso 1 de 3» con una barra (H1) y la flecha de arriba vuelve a la lista (H3). Tiene los mismos campos que la versión de escritorio, incluidos el costo de diagnóstico y las dos casillas de privacidad (H4).

![A4 Nueva orden en celular, paso 1: cliente y equipo: wireframe y mockup](../assets/images/fig-43-a4-1-nueva-orden-movil.png)

*Figura 43. A4 Nueva orden en celular, paso 1: cliente y equipo: wireframe y mockup.*


### 4.5.14 A4 Nueva orden en celular, paso 2: estado de ingreso

**User stories:** US24.

Es el paso donde el celular aporta más: las fotos se toman con su cámara en el momento. Los botones «OK / Con daño» quedan a la derecha, al alcance del pulgar (ley de Fitts).

![A4 Nueva orden en celular, paso 2: estado de ingreso: wireframe y mockup](../assets/images/fig-44-a4-2-nueva-orden-movil.png)

*Figura 44. A4 Nueva orden en celular, paso 2: estado de ingreso: wireframe y mockup.*


### 4.5.15 A4 Nueva orden en celular, paso 3: confirmación

**User stories:** US06.

Muestra el código en grande y el QR, que el cliente puede escanear directamente de la pantalla, y ofrece las mismas tres salidas que en escritorio (regla de cierre de Shneiderman).

![A4 Nueva orden en celular, paso 3: confirmación: wireframe y mockup](../assets/images/fig-45-a4-3-nueva-orden-movil.png)

*Figura 45. A4 Nueva orden en celular, paso 3: confirmación: wireframe y mockup.*


### 4.5.16 A5 Orden recibida

**User stories:** US08, US09, US10.

Es el detalle que se abre al terminar el registro. La acción principal es «Iniciar diagnóstico» (escenario 1 de US09) y todavía no hay técnico, así que la tarjeta ofrece «Asignar». Las tarjetas de diagnóstico y presupuesto explican qué falta para completarlas en vez de quedar vacías (H1, H10).

![A5 Orden recibida: wireframe](../assets/images/fig-46-a5-recibido-wireframe.png)

*Figura 46. A5 Orden recibida: wireframe.*

![A5 Orden recibida: mockup](../assets/images/fig-47-a5-recibido-mockup.png)

*Figura 47. A5 Orden recibida: mockup.*


### 4.5.17 A5 Orden en diagnóstico

**User stories:** US08, US09, US12, US13.

«Crear presupuesto» abre A6, donde el técnico escribe el diagnóstico y los ítems en un solo paso. Si el equipo no tiene reparación, se marca en esa misma pantalla y la orden pasa a «Por devolver» (escenario 3 de US09). Así el primer presupuesto se crea desde el estado que corresponde (H5, Figura 9).

![A5 Orden en diagnóstico: wireframe](../assets/images/fig-48-a5-en-diagnostico-wireframe.png)

*Figura 48. A5 Orden en diagnóstico: wireframe.*

![A5 Orden en diagnóstico: mockup](../assets/images/fig-49-a5-en-diagnostico-mockup.png)

*Figura 49. A5 Orden en diagnóstico: mockup.*


### 4.5.18 A5 Diálogo: el cliente desiste

**User stories:** US09.

El cliente puede arrepentirse antes de recibir el presupuesto (escenario 5 de US09). El diálogo pide el motivo y dice qué se cobra: el diagnóstico, solo si ya empezó. También avisa a qué estado pasa la orden (H1, H5).

![A5 Diálogo: el cliente desiste: wireframe](../assets/images/fig-50-a5-cliente-desiste-wireframe.png)

*Figura 50. A5 Diálogo: el cliente desiste: wireframe.*

![A5 Diálogo: el cliente desiste: mockup](../assets/images/fig-51-a5-cliente-desiste-mockup.png)

*Figura 51. A5 Diálogo: el cliente desiste: mockup.*


### 4.5.19 A5 Detalle de la orden, esperando aprobación

**User stories:** US08, US10, US27, US28.

El detalle de la orden reúne en tarjetas separadas el estado de ingreso con la falla que reportó el cliente, el diagnóstico y su costo, el presupuesto, el cliente, el técnico, el historial y el QR (proximidad y región común). El encabezado muestra solo las acciones que el estado permite (H5, Figura 9): mientras la orden espera la respuesta del cliente, se puede registrar una aprobación presencial o reenviar el enlace, pero no cambiar el estado a mano ni registrar la entrega.

![A5 Detalle de la orden, esperando aprobación: wireframe](../assets/images/fig-52-a5-detalle-orden-wireframe.png)

*Figura 52. A5 Detalle de la orden, esperando aprobación: wireframe.*

![A5 Detalle de la orden, esperando aprobación: mockup](../assets/images/fig-53-a5-detalle-orden-mockup.png)

*Figura 53. A5 Detalle de la orden, esperando aprobación: mockup.*


### 4.5.20 A5 Menú de acciones

**User stories:** US05, US33, US37.

El botón ⋮ del encabezado agrupa las acciones que se usan poco: corregir los datos del cliente, regenerar el código, ver la auditoría y copiar el enlace de seguimiento. Cada opción explica en una línea qué hace (H6, H10), y las tres primeras abren sus propios diálogos.

![A5 Menú de acciones: wireframe](../assets/images/fig-54-a5-menu-acciones-wireframe.png)

*Figura 54. A5 Menú de acciones: wireframe.*

![A5 Menú de acciones: mockup](../assets/images/fig-55-a5-menu-acciones-mockup.png)

*Figura 55. A5 Menú de acciones: mockup.*


### 4.5.21 A5 Orden en reparación

**User stories:** US08, US09, US26.

Cuando el cliente aprueba, la acción principal pasa a ser «Cambiar estado» y el presupuesto muestra quién lo aprobó, cuándo y por qué medio (H1). El historial registra el paso a «En reparación» en ese mismo momento y a nombre del cliente, porque las dos cosas ocurren juntas (escenario 1 de US14). «Crear presupuesto adicional» aparece solo en este estado, porque es el único en el que US26 lo permite (H5).

![A5 Orden en reparación: wireframe](../assets/images/fig-56-a5-en-reparacion-wireframe.png)

*Figura 56. A5 Orden en reparación: wireframe.*

![A5 Orden en reparación: mockup](../assets/images/fig-57-a5-en-reparacion-mockup.png)

*Figura 57. A5 Orden en reparación: mockup.*


### 4.5.22 A5 Orden lista para recoger

**User stories:** US09, US11, US19, US25.

Es el mismo detalle cuando la reparación terminó. La acción principal del encabezado es «Registrar entrega», en el mismo lugar que las acciones de los otros estados (H4), y abre el diálogo de la entrega con los días de garantía. Las acciones de presupuesto se ocultan porque ya no aplican (H8). En los estados que esperan recojo, la tarjeta del cliente agrega «Registrar llamada», para quien no recibe avisos por correo ni WhatsApp (escenario 5 de US25).

![A5 Orden lista para recoger: wireframe](../assets/images/fig-58-a5-lista-para-recoger-wireframe.png)

*Figura 58. A5 Orden lista para recoger: wireframe.*

![A5 Orden lista para recoger: mockup](../assets/images/fig-59-a5-lista-para-recoger-mockup.png)

*Figura 59. A5 Orden lista para recoger: mockup.*


### 4.5.23 A5 Diálogo: cambiar estado

**User stories:** US09.

El diálogo muestra solo los estados a los que se puede pasar desde «En reparación», según el ciclo de vida de la Figura 9: «Listo para recoger» o, si la reparación no se pudo completar, «Por devolver», que exige una nota con el motivo (H5, escenario 4 de US09). «Esperando aprobación» no se elige a mano: la orden pasa a ese estado al enviar un presupuesto. El diálogo avisa que el cliente recibirá un mensaje por WhatsApp (H1). Al confirmar, un aviso permite cancelar durante 5 segundos (H3).

![A5 Diálogo: cambiar estado: wireframe](../assets/images/fig-60-a5-cambiar-estado-wireframe.png)

*Figura 60. A5 Diálogo: cambiar estado: wireframe.*

![A5 Diálogo: cambiar estado: mockup](../assets/images/fig-61-a5-cambiar-estado-mockup.png)

*Figura 61. A5 Diálogo: cambiar estado: mockup.*


### 4.5.24 A5 Diálogo: registrar entrega

**User stories:** US11.

La entrega resume el equipo, el cliente y el total, propone los días de garantía del presupuesto aprobado y calcula en el momento la fecha en que vence (H1). La casilla «El cliente revisó el equipo» deja constancia antes de cerrar la orden (H5). Al confirmar, la orden pasa a «Entregado».

![A5 Diálogo: registrar entrega: wireframe](../assets/images/fig-62-a5-registrar-entrega-wireframe.png)

*Figura 62. A5 Diálogo: registrar entrega: wireframe.*

![A5 Diálogo: registrar entrega: mockup](../assets/images/fig-63-a5-registrar-entrega-mockup.png)

*Figura 63. A5 Diálogo: registrar entrega: mockup.*


### 4.5.25 A5 Orden entregada

**User stories:** US08, US11, US39.

La orden entregada muestra hasta cuándo dura la garantía y su acción principal es «Registrar reingreso», por si el equipo vuelve con la misma falla. La acción aparece solo mientras la garantía está vigente (H5, escenario 4 de US39). El técnico ya no se puede cambiar, porque la orden está cerrada.

![A5 Orden entregada: wireframe](../assets/images/fig-64-a5-entregado-wireframe.png)

*Figura 64. A5 Orden entregada: wireframe.*

![A5 Orden entregada: mockup](../assets/images/fig-65-a5-entregado-mockup.png)

*Figura 65. A5 Orden entregada: mockup.*


### 4.5.26 A5 Diálogo: registrar reingreso por garantía

**User stories:** US39.

Muestra la orden original, la vigencia de la garantía y el costo de diagnóstico en cero, para que quede claro antes de confirmar. Se crea una orden nueva, con su propio código y vinculada a la original (escenario 1 de US39).

![A5 Diálogo: registrar reingreso por garantía: wireframe](../assets/images/fig-66-a5-registrar-reingreso-wireframe.png)

*Figura 66. A5 Diálogo: registrar reingreso por garantía: wireframe.*

![A5 Diálogo: registrar reingreso por garantía: mockup](../assets/images/fig-67-a5-registrar-reingreso-mockup.png)

*Figura 67. A5 Diálogo: registrar reingreso por garantía: mockup.*


### 4.5.27 A5 Reingreso en diagnóstico

**User stories:** US39.

El aviso superior enlaza con la orden original (H6). El técnico decide si la garantía cubre la falla: si la cubre, la orden pasa a reparación sin presupuesto; si no, se necesita un presupuesto aprobado, como en cualquier orden (escenarios 2 y 3 de US39). En los dos casos escribe el **motivo de la decisión**, que es obligatorio y queda en el historial; si lo deja vacío, el error aparece junto al campo (H5, H9). La ayuda le avisa que el cliente leerá ese motivo cuando la garantía no cubra la falla. La sección 4.6.24 muestra qué pasa después de cada respuesta.

![A5 Reingreso en diagnóstico: wireframe](../assets/images/fig-68-a5-reingreso-diagnostico-wireframe.png)

*Figura 68. A5 Reingreso en diagnóstico: wireframe.*

![A5 Reingreso en diagnóstico: mockup](../assets/images/fig-69-a5-reingreso-diagnostico-mockup.png)

*Figura 69. A5 Reingreso en diagnóstico: mockup.*


### 4.5.28 A5 Orden por devolver

**User stories:** US08, US11, US15.

El presupuesto aparece como rechazado, con quién respondió y cuándo, y la tarjeta de diagnóstico aclara que es lo único que se cobra. La acción principal es «Registrar devolución» (H1, H8).

![A5 Orden por devolver: wireframe](../assets/images/fig-70-a5-por-devolver-wireframe.png)

*Figura 70. A5 Orden por devolver: wireframe.*

![A5 Orden por devolver: mockup](../assets/images/fig-71-a5-por-devolver-mockup.png)

*Figura 71. A5 Orden por devolver: mockup.*


### 4.5.29 A5 Diálogo: registrar devolución

**User stories:** US11.

Es el equivalente de la entrega cuando el equipo se devuelve sin reparar: indica el motivo y el total por cobrar, pide confirmar que el cliente recibió su equipo y sus accesorios, y aclara que no genera garantía (escenario 2 de US11).

![A5 Diálogo: registrar devolución: wireframe](../assets/images/fig-72-a5-registrar-devolucion-wireframe.png)

*Figura 72. A5 Diálogo: registrar devolución: wireframe.*

![A5 Diálogo: registrar devolución: mockup](../assets/images/fig-73-a5-registrar-devolucion-mockup.png)

*Figura 73. A5 Diálogo: registrar devolución: mockup.*


### 4.5.30 A5 Orden que nadie recogió

**User stories:** US25.

Cuando pasan 30 días desde el primer aviso y ya se enviaron dos, un mensaje explica la situación y aparece «Marcar como abandonado», solo para el dueño. «Registrar entrega» sigue siendo la acción principal, porque lo mejor es que el cliente recoja su equipo (H5, H9).

![A5 Orden que nadie recogió: wireframe](../assets/images/fig-74-a5-plazo-vencido-wireframe.png)

*Figura 74. A5 Orden que nadie recogió: wireframe.*

![A5 Orden que nadie recogió: mockup](../assets/images/fig-75-a5-plazo-vencido-mockup.png)

*Figura 75. A5 Orden que nadie recogió: mockup.*


### 4.5.31 A5 Diálogo: marcar como abandonado

**User stories:** US25.

El diálogo resume las fechas de los avisos y recuerda que el equipo sigue siendo del cliente: FixTrack no autoriza a venderlo ni a desecharlo (escenario 3 de US25). Por sus consecuencias, pide una confirmación expresa y usa el color de error (H5).

![A5 Diálogo: marcar como abandonado: wireframe](../assets/images/fig-76-a5-abandonado-wireframe.png)

*Figura 76. A5 Diálogo: marcar como abandonado: wireframe.*

![A5 Diálogo: marcar como abandonado: mockup](../assets/images/fig-77-a5-abandonado-mockup.png)

*Figura 77. A5 Diálogo: marcar como abandonado: mockup.*


### 4.5.32 A5 Diálogo: aprobación presencial

**User stories:** US28.

Para el cliente que responde en el mostrador, el diálogo registra si aprueba o rechaza con su firma en pantalla o con la foto del documento firmado. La nota recuerda que la firma cubre los repuestos alternativos, como exige el art. 23.1 del Código del Consumidor.

![A5 Diálogo: aprobación presencial: wireframe](../assets/images/fig-78-a5-aprobacion-presencial-wireframe.png)

*Figura 78. A5 Diálogo: aprobación presencial: wireframe.*

![A5 Diálogo: aprobación presencial: mockup](../assets/images/fig-79-a5-aprobacion-presencial-mockup.png)

*Figura 79. A5 Diálogo: aprobación presencial: mockup.*


### 4.5.33 A5 Diálogo: regenerar el código

**User stories:** US33.

Regenerar el código es una acción que no se puede deshacer: el código anterior y su QR dejan de funcionar. Por eso pide confirmación, explica la consecuencia y usa el color de error en el botón (H5).

![A5 Diálogo: regenerar el código: wireframe](../assets/images/fig-80-a5-regenerar-codigo-wireframe.png)

*Figura 80. A5 Diálogo: regenerar el código: wireframe.*

![A5 Diálogo: regenerar el código: mockup](../assets/images/fig-81-a5-regenerar-codigo-mockup.png)

*Figura 81. A5 Diálogo: regenerar el código: mockup.*


### 4.5.34 A5 Auditoría de la orden

**User stories:** US37.

La auditoría se abre en un panel lateral sin salir del detalle (H3) y muestra cada acción con fecha, autor, canal e IP, en orden cronológico. Solo la ve el dueño del taller (escenario 2 de US37).

![A5 Auditoría de la orden: wireframe](../assets/images/fig-82-a5-auditoria-wireframe.png)

*Figura 82. A5 Auditoría de la orden: wireframe.*

![A5 Auditoría de la orden: mockup](../assets/images/fig-83-a5-auditoria-mockup.png)

*Figura 83. A5 Auditoría de la orden: mockup.*


### 4.5.35 A5 Orden recibida en celular

**User stories:** US08, US09.

Es la orden que se abre al terminar el registro desde el celular, con «Iniciar diagnóstico» y «El cliente desiste» en la barra inferior. El presupuesto se escribe en escritorio, porque la tabla de ítems necesita una pantalla ancha.

![A5 Orden recibida en celular: wireframe y mockup](../assets/images/fig-84-a5-recibido-movil.png)

*Figura 84. A5 Orden recibida en celular: wireframe y mockup.*


### 4.5.36 A5 Detalle de la orden en celular

**User stories:** US08, US09, US11.

En celular las tarjetas del detalle se apilan en una columna y las acciones principales quedan en una barra fija abajo, al alcance del pulgar (ley de Fitts), sin tapar el contenido enfocado (WCAG 2.4.11). Las acciones son las mismas que en escritorio para ese estado: «Registrar aprobación» y «Reenviar enlace» (H4). También muestra el costo de diagnóstico.

![A5 Detalle de la orden en celular: wireframe y mockup](../assets/images/fig-85-a5-detalle-movil.png)

*Figura 85. A5 Detalle de la orden en celular: wireframe y mockup.*


### 4.5.37 A6 Diagnóstico y presupuesto

**User stories:** US12, US13, US26.

El editor de presupuesto muestra a la derecha una vista previa de lo que verá el cliente (H6). Cada repuesto se marca como original, alternativo o usado, con la nota de que el cliente debe aceptar los dos últimos (US13). La vista previa incluye el costo de diagnóstico, y la vigencia viene con 7 días por defecto y una explicación de qué pasa cuando vence (H5).

![A6 Diagnóstico y presupuesto: wireframe](../assets/images/fig-86-a6-diagnostico-presupuesto-wireframe.png)

*Figura 86. A6 Diagnóstico y presupuesto: wireframe.*

![A6 Diagnóstico y presupuesto: mockup](../assets/images/fig-87-a6-diagnostico-presupuesto-mockup.png)

*Figura 87. A6 Diagnóstico y presupuesto: mockup.*


### 4.5.38 A6 Presupuesto vencido

**User stories:** US29.

Cuando el presupuesto vence, la pantalla explica por qué con un aviso y ofrece solo las dos salidas posibles: emitir una nueva versión o enviar la orden a «Por devolver» (H9, ciclo de vida de la sección 3.3).

![A6 Presupuesto vencido: wireframe](../assets/images/fig-88-a6e-presupuesto-vencido-wireframe.png)

*Figura 88. A6 Presupuesto vencido: wireframe.*

![A6 Presupuesto vencido: mockup](../assets/images/fig-89-a6e-presupuesto-vencido-mockup.png)

*Figura 89. A6 Presupuesto vencido: mockup.*


### 4.5.39 A7 Configuración: perfil del taller

**User stories:** US31.

La configuración se divide en tres pestañas: perfil, plazos y avisos, e idioma y apariencia (ley de Hick). La primera reúne lo que el cliente ve en la página pública del taller: nombre, logo (PNG, JPG o WebP de hasta 2 MB), dirección, horario y contacto. La dirección web se puede copiar pero no editar, porque los comprobantes impresos ya la usan (H5).

![A7 Configuración: perfil del taller: wireframe](../assets/images/fig-90-a7-configuracion-wireframe.png)

*Figura 90. A7 Configuración: perfil del taller: wireframe.*

![A7 Configuración: perfil del taller: mockup](../assets/images/fig-91-a7-configuracion-mockup.png)

*Figura 91. A7 Configuración: perfil del taller: mockup.*


### 4.5.40 A7 Configuración: idioma y apariencia

**User stories:** US23, US40.

El idioma puede ser español o inglés, y la elección se guarda para las siguientes visitas (escenario 2 de US23). En «Apariencia» se elige el modo claro, el oscuro o «Igual que mi equipo», que viene marcado y sigue lo que tenga el celular o la computadora (escenario 1 de US40). Cada opción lleva ícono y una línea que dice cuándo conviene (H6, H10).

![A7 Configuración: idioma y apariencia: wireframe](../assets/images/fig-92-a7-idioma-wireframe.png)

*Figura 92. A7 Configuración: idioma y apariencia: wireframe.*

![A7 Configuración: idioma y apariencia: mockup](../assets/images/fig-93-a7-idioma-mockup.png)

*Figura 93. A7 Configuración: idioma y apariencia: mockup.*


### 4.5.41 A7 Configuración: plazos y avisos

**User stories:** US25, US31.

La segunda pestaña reúne los valores por defecto del taller: vigencia del presupuesto (7 días), plazo para recoger (15 días) y garantía (90 días), además de los interruptores que activan o desactivan los avisos por WhatsApp y por correo (escenario 4 de US31). El recordatorio y el abandono (30 días y 2 avisos) se muestran como texto y no como campos, porque US25 los fija igual para todos los talleres (H5). Cada línea explica qué pasa cuando se cumple el plazo, por ejemplo que el dueño confirma el abandono y que FixTrack no dispone del equipo (H10), con las mismas palabras de los estados de la orden (H2, H4).

![A7 Configuración: plazos y avisos: wireframe](../assets/images/fig-94-a7-plazos-avisos-wireframe.png)

*Figura 94. A7 Configuración: plazos y avisos: wireframe.*

![A7 Configuración: plazos y avisos: mockup](../assets/images/fig-95-a7-plazos-avisos-mockup.png)

*Figura 95. A7 Configuración: plazos y avisos: mockup.*


### 4.5.42 A8 Personal: lista y acciones

**User stories:** US22.

La lista muestra el rol y el estado de cada persona, incluidas las invitaciones pendientes, que aún no tienen nombre porque lo escribe la persona al aceptar (H1). El menú de cada fila tiene solo dos acciones (ley de Hick): «Cambiar rol» y «Desactivar cuenta», o «Reenviar» y «Anular» si la invitación sigue pendiente.

![A8 Personal: lista y acciones: wireframe](../assets/images/fig-96-a8-lista-wireframe.png)

*Figura 96. A8 Personal: lista y acciones: wireframe.*

![A8 Personal: lista y acciones: mockup](../assets/images/fig-97-a8-lista-mockup.png)

*Figura 97. A8 Personal: lista y acciones: mockup.*


### 4.5.43 A8 Personal: invitar a una persona

**User stories:** US22.

Al invitar a una persona, cada rol muestra una descripción breve de lo que puede hacer, para elegir sin tener que recordar los permisos (H6). Se puede invitar como recepcionista o técnico; el rol «Dueño» no se ofrece, porque corresponde a quien registró el taller (H5). La invitación se abre en un panel lateral sin salir de la lista (H3). La persona la acepta en la pantalla de la sección 4.6.25.

![A8 Personal: invitar a una persona: wireframe](../assets/images/fig-98-a8-personal-wireframe.png)

*Figura 98. A8 Personal: invitar a una persona: wireframe.*

![A8 Personal: invitar a una persona: mockup](../assets/images/fig-99-a8-personal-mockup.png)

*Figura 99. A8 Personal: invitar a una persona: mockup.*


### 4.5.44 A8 Diálogo: desactivar una cuenta

**User stories:** US22.

Explica las consecuencias antes de confirmar: se cierran las sesiones abiertas, las órdenes asignadas quedan sin técnico y los registros de esa persona se conservan (escenario 3 de US22). Se habla de «desactivar» y no de «eliminar» porque se puede revertir (H3, H5).

![A8 Diálogo: desactivar una cuenta: wireframe](../assets/images/fig-100-a8-desactivar-wireframe.png)

*Figura 100. A8 Diálogo: desactivar una cuenta: wireframe.*

![A8 Diálogo: desactivar una cuenta: mockup](../assets/images/fig-101-a8-desactivar-mockup.png)

*Figura 101. A8 Diálogo: desactivar una cuenta: mockup.*

## 4.6 Aplicación web: cliente

La vista del cliente se diseñó primero para celular, la clase de ventana compacta. Muestra el nombre y el logo del taller, y FixTrack queda en el pie de página («Con la tecnología de FixTrack»), como pide el modelo multi-tenant.

### 4.6.1 C1 Página pública del taller y consulta por código

**User stories:** US16, US32.

El código se puede escribir en la landing o en la página pública del taller. El campo del código explica dónde encontrarlo y, si el código no existe, el error dice cómo corregirlo (H9, H10). También ofrece escanear el QR (US17). La información del taller incluye la garantía por defecto (US32).

![C1 Página pública del taller y consulta por código: wireframe y mockup](../assets/images/fig-102-c1-pagina-taller.png)

*Figura 102. C1 Página pública del taller y consulta por código: wireframe y mockup.*


### 4.6.2 C1 Taller no encontrado

**User stories:** US32.

Si la dirección no existe o el taller ya no está activo, la página lo dice sin mostrar datos internos y ofrece otra forma de seguir la reparación (H9, escenario 2 de US32). Lleva la marca FixTrack porque no hay un taller que mostrar.

![C1 Taller no encontrado: wireframe y mockup](../assets/images/fig-103-c1-no-encontrado.png)

*Figura 103. C1 Taller no encontrado: wireframe y mockup.*


### 4.6.3 C2 Seguimiento de la orden

**User stories:** US16, US17, US19.

El seguimiento muestra el estado actual en dos lugares, el chip y el paso resaltado de la línea de tiempo (H1). Cada estado lleva ícono y texto, no solo color (WCAG 1.4.1). La tarjeta «¿Qué sigue?» dice qué pasa ahora y cómo se le avisará (regla de cierre), y el presupuesto muestra el tipo de repuesto, lo que pidió la persona Lucía. «Ver detalle» abre el presupuesto en solo lectura (ES03).

![C2 Seguimiento de la orden: wireframe y mockup](../assets/images/fig-104-c2-seguimiento.png)

*Figura 104. C2 Seguimiento de la orden: wireframe y mockup.*


### 4.6.4 C2 Presupuesto por responder

**User stories:** US16, US19, US27.

Mientras la orden está en «Esperando aprobación», el seguimiento muestra el total y la vigencia, pero no permite responder: quien solo conoce el código no puede aprobar ni rechazar (ES03). En su lugar explica por qué y ofrece «Reenviarme el enlace», que llega solo al WhatsApp o correo registrado en la orden (H9, US27).

![C2 Presupuesto por responder: wireframe y mockup](../assets/images/fig-105-c2-presupuesto-por-responder.png)

*Figura 105. C2 Presupuesto por responder: wireframe y mockup.*


### 4.6.5 C2 Seguimiento cargando

**User stories:** US16.

Mientras se carga la orden, el cliente ve el esqueleto de la tarjeta y de la línea de tiempo con la misma forma que tendrá la pantalla (H1).

![C2 Seguimiento cargando: wireframe y mockup](../assets/images/fig-106-c2-seguimiento-cargando.png)

*Figura 106. C2 Seguimiento cargando: wireframe y mockup.*


### 4.6.6 C2 Seguimiento: listo para recoger

**User stories:** US19, US25.

Cuando el equipo está listo, el estado se muestra con el color de éxito y la tarjeta «¿Qué sigue?» cambia: indica el horario del taller, la dirección y el plazo para recoger antes de que la orden pase a «Abandonado» (US25).

![C2 Seguimiento: listo para recoger: wireframe y mockup](../assets/images/fig-107-c2-listo-recoger.png)

*Figura 107. C2 Seguimiento: listo para recoger: wireframe y mockup.*


### 4.6.7 C2 Seguimiento: por devolver

**User stories:** US15, US19.

Si el cliente rechazó el presupuesto o el equipo no tiene reparación, la pantalla lo explica sin culpar a nadie, indica que puede recoger el equipo sin reparar y cuánto cuesta el diagnóstico informado (H9, US11). «Ver detalle» abre el presupuesto rechazado.

![C2 Seguimiento: por devolver: wireframe y mockup](../assets/images/fig-108-c2-por-devolver.png)

*Figura 108. C2 Seguimiento: por devolver: wireframe y mockup.*


### 4.6.8 C2 Equipo entregado

**User stories:** US16, US19, US11.

Cierra el ciclo de la orden para el cliente. La línea de tiempo marca «Entregado» como paso actual y termina con la fecha de fin de la garantía, y «¿Qué sigue?» explica qué cubre la garantía y qué hacer si el equipo vuelve a fallar (H1, H10). El botón de cómo llegar ya no aparece.

![C2 Equipo entregado: wireframe y mockup](../assets/images/fig-109-c2-entregado.png)

*Figura 109. C2 Equipo entregado: wireframe y mockup.*


### 4.6.9 C3 Aprobar presupuesto

**User stories:** US14.

El presupuesto muestra el diagnóstico, el detalle con el tipo de repuesto, el tiempo estimado, la garantía, la fecha de vencimiento y dice cuánto se paga en total si se aprueba, con el diagnóstico incluido. Debajo de los botones se explica qué paga si rechaza (H5). «Aprobar presupuesto» es la acción principal y «Rechazar» queda debajo, separada y con menor peso (ley de Fitts). A esta pantalla se llega únicamente desde el enlace de un solo uso del aviso, nunca desde el código o el QR (ES03).

![C3 Aprobar presupuesto: wireframe y mockup](../assets/images/fig-110-c3-aprobar-presupuesto.png)

*Figura 110. C3 Aprobar presupuesto: wireframe y mockup.*


### 4.6.10 C3 Presupuesto con repuesto alternativo

**User stories:** US13, US14.

Cuando el presupuesto incluye un repuesto alternativo o usado, el ítem se destaca con color, ícono y texto, y explica qué significa sin jerga (H2). «Aprobar presupuesto» permanece deshabilitado hasta que el cliente marca «Acepto que se use este repuesto alternativo», y una nota dice por qué (H5, H9). Así queda registrada la aceptación expresa que piden US13 y el Código del Consumidor.

![C3 Presupuesto con repuesto alternativo: wireframe y mockup](../assets/images/fig-111-c3-repuesto-alternativo.png)

*Figura 111. C3 Presupuesto con repuesto alternativo: wireframe y mockup.*


### 4.6.11 C3 Confirmación del rechazo

**User stories:** US15.

Rechazar pide confirmación y explica la consecuencia: el equipo se devuelve sin reparar y solo se paga el diagnóstico informado (H5). El botón destructivo usa el color de error y hay una salida para volver (H3).

![C3 Confirmación del rechazo: wireframe y mockup](../assets/images/fig-112-c3b-rechazo.png)

*Figura 112. C3 Confirmación del rechazo: wireframe y mockup.*


### 4.6.12 C3 Presupuesto aprobado

**User stories:** US14.

La confirmación de la aprobación cierra el flujo: dice qué pasó y cómo se avisará cuando el equipo esté listo (regla de cierre).

![C3 Presupuesto aprobado: wireframe y mockup](../assets/images/fig-113-c3c-aprobado.png)

*Figura 113. C3 Presupuesto aprobado: wireframe y mockup.*


### 4.6.13 C3 Presupuesto en solo lectura

**User stories:** US14, US16.

Es el detalle que se abre desde el seguimiento cuando el presupuesto ya fue respondido. Muestra el diagnóstico, los ítems, el total y la fecha de la respuesta, sin botones de aprobar ni rechazar (H5, ES03).

![C3 Presupuesto en solo lectura: wireframe y mockup](../assets/images/fig-114-c3-solo-lectura.png)

*Figura 114. C3 Presupuesto en solo lectura: wireframe y mockup.*


### 4.6.14 C3 Presupuesto rechazado

**User stories:** US15, US16.

Es el mismo detalle en solo lectura cuando el cliente rechazó. Muestra la fecha de la respuesta y recuerda que al recoger el equipo solo paga el diagnóstico (H1).

![C3 Presupuesto rechazado: wireframe y mockup](../assets/images/fig-115-c3-rechazado.png)

*Figura 115. C3 Presupuesto rechazado: wireframe y mockup.*


### 4.6.15 C3 Presupuesto vencido

**User stories:** US14, US29.

Si el cliente abre el enlace después de la fecha de vencimiento, ve el detalle sin los botones de respuesta, la razón y qué hacer: contactar al taller para que envíe una nueva versión (H9, escenario 2 de US14). «Volver al seguimiento» abre el estado de la Figura 135, que también dice «Vencido».

![C3 Presupuesto vencido: wireframe y mockup](../assets/images/fig-116-c3-vencido.png)

*Figura 116. C3 Presupuesto vencido: wireframe y mockup.*


### 4.6.16 C4 Crear cuenta de cliente

**User stories:** US34.

La cuenta es opcional. La pantalla explica para qué sirve, muestra el requisito de la contraseña antes de escribirla, al menos 15 caracteres como pide NF03 (H5) y pide aceptar la política de privacidad según la Ley 29733. «Ya tengo cuenta» lleva al inicio de sesión del cliente (sección 4.6.25).

![C4 Crear cuenta de cliente: wireframe y mockup](../assets/images/fig-117-c4a-crear-cuenta.png)

*Figura 117. C4 Crear cuenta de cliente: wireframe y mockup.*


### 4.6.17 C4 Verificar el correo

**User stories:** US34.

La cuenta no da acceso a órdenes hasta verificar el correo (escenario 1 de US34). La pantalla dice a qué dirección se envió el enlace y cuánto dura, y permite reenviarlo (H1, H3).

![C4 Verificar el correo: wireframe y mockup](../assets/images/fig-118-c4a-verificar-correo.png)

*Figura 118. C4 Verificar el correo: wireframe y mockup.*


### 4.6.18 C4 Mis reparaciones sin órdenes

**User stories:** US35, US36.

Una cuenta nueva empieza vacía. En lugar de una lista en blanco, explica cómo vincular una orden y pone el campo del código ahí mismo (H10, escenario 2 de US35).

![C4 Mis reparaciones sin órdenes: wireframe y mockup](../assets/images/fig-119-c4b-sin-ordenes.png)

*Figura 119. C4 Mis reparaciones sin órdenes: wireframe y mockup.*


### 4.6.19 C4 Confirmar que la orden es tuya

**User stories:** US36, ES10.

Conocer el código no basta para vincular una orden: se envía un segundo código al contacto registrado, del que solo se muestran los últimos dígitos. Indica los intentos disponibles y qué hacer si el cliente ya no usa ese contacto (H5, H9, ES10).

![C4 Confirmar que la orden es tuya: wireframe y mockup](../assets/images/fig-120-c4b-confirmar-codigo.png)

*Figura 120. C4 Confirmar que la orden es tuya: wireframe y mockup.*


### 4.6.20 C4 Mis reparaciones

**User stories:** US35, US36.

«Mis reparaciones» reúne las órdenes del cliente de distintos talleres, cada una con su estado y su garantía (escenario 1 de US35). Para agregar una orden basta con su código (US36).

![C4 Mis reparaciones: wireframe y mockup](../assets/images/fig-121-c4b-mis-reparaciones.png)

*Figura 121. C4 Mis reparaciones: wireframe y mockup.*


### 4.6.21 N1 Aviso por WhatsApp

**User stories:** US30.

Los avisos de WhatsApp usan un tono corto y amable y llevan siempre el enlace a la pantalla que corresponde, para que el cliente no tenga que buscar nada (H6). WhatsApp muestra como remitente el nombre asociado al número que envía \[S73\], y todos los talleres comparten el de FixTrack; por eso cada mensaje empieza por el nombre del taller, y el primero explica cómo dejar de recibirlos (H2, escenario 3 de US30).

![N1 Aviso por WhatsApp: wireframe y mockup](../assets/images/fig-122-n1a-aviso-whatsapp.png)

*Figura 122. N1 Aviso por WhatsApp: wireframe y mockup.*


### 4.6.22 N1 Aviso por correo

**User stories:** US18.

El correo repite el estado con el mismo chip y el mismo nombre que la aplicación (H4) y ofrece dejar de recibir avisos por ese medio (escenario 4 de US18).

![N1 Aviso por correo: wireframe y mockup](../assets/images/fig-123-n1b-aviso-correo.png)

*Figura 123. N1 Aviso por correo: wireframe y mockup.*

### 4.6.23 Modo oscuro

**User stories:** US40.

El modo oscuro cubre la landing, la aplicación del taller y la vista del cliente. No es otro diseño: las pantallas tienen la misma estructura, así que comparten los wireframes de las secciones 4.4 a 4.6, y solo cambia el valor de cada rol de color (Tabla 4.5). Por eso se muestran aquí las pantallas más usadas y la landing, y el resto se puede ver en el prototipo con el ícono de luna.

La paleta es gris con muy poco verde. El turquesa queda para la acción principal, los enlaces y los pasos completados, y los estados conservan su ícono, texto y color (sección 4.1.4). Se cambia con el ícono de luna o sol del encabezado, sin salir de la pantalla (H7, escenario 2 de US40), o desde Configuración. En el celular, el personal lo cambia en Configuración, y la vista «Mis reparaciones» del cliente sigue el modo ya elegido. Las capturas de la aplicación que aparecen en la landing cambian con el modo. Solo quedan fuera los avisos N1, que dependen de WhatsApp y del correo de cada persona.

![A2 Inicio de sesión en modo oscuro](../assets/images/fig-124-a2-modo-oscuro-mockup.png)

*Figura 124. A2 Inicio de sesión en modo oscuro.*

![A3 Lista de órdenes en modo oscuro](../assets/images/fig-125-a3-modo-oscuro-mockup.png)

*Figura 125. A3 Lista de órdenes en modo oscuro.*

![A5 Detalle de la orden en modo oscuro](../assets/images/fig-126-a5-modo-oscuro-mockup.png)

*Figura 126. A5 Detalle de la orden en modo oscuro.*

![C2 Seguimiento de la orden en modo claro y oscuro](../assets/images/fig-127-c2-modo-oscuro.png)

*Figura 127. C2 Seguimiento de la orden en modo claro y oscuro.*

![L1 Landing page en modo oscuro](../assets/images/fig-128-l1-modo-oscuro-mockup.png)

*Figura 128. L1 Landing page en modo oscuro.*

![L1 Landing page en celular en modo claro y oscuro](../assets/images/fig-129-l1-movil-modo-oscuro.png)

*Figura 129. L1 Landing page en celular en modo claro y oscuro.*

### 4.6.24 Estados de la garantía y del presupuesto vencido

**User stories:** US14, US16, US29, US39.

Son cuatro estados de pantallas que ya se mostraron, no pantallas nuevas: conservan la misma estructura y solo cambian los datos y las acciones disponibles.

**Si la garantía cubre la falla**, el reingreso pasa a «En reparación» con su propio código. El motivo aparece en el diagnóstico y en el historial, y no hay presupuesto ni cobro (H1, escenario 2 de US39).

![A5 Reingreso en reparación: wireframe](../assets/images/fig-130-a5-reingreso-reparacion-wireframe.png)

*Figura 130. A5 Reingreso en reparación: wireframe.*

![A5 Reingreso en reparación: mockup](../assets/images/fig-131-a5-reingreso-reparacion-mockup.png)

*Figura 131. A5 Reingreso en reparación: mockup.*

**Si la garantía no la cubre**, el técnico prepara el presupuesto del reingreso, no el de la orden original. El aviso superior repite el motivo que acaba de registrar y la vista previa muestra cómo lo verá el cliente (H1, H6, escenario 3 de US39).

![A6 Presupuesto de un reingreso no cubierto: wireframe](../assets/images/fig-132-a6-reingreso-no-cubierto-wireframe.png)

*Figura 132. A6 Presupuesto de un reingreso no cubierto: wireframe.*

![A6 Presupuesto de un reingreso no cubierto: mockup](../assets/images/fig-133-a6-reingreso-no-cubierto-mockup.png)

*Figura 133. A6 Presupuesto de un reingreso no cubierto: mockup.*

El cliente que vuelve con garantía espera no pagar, así que su presupuesto empieza por el motivo, antes del diagnóstico y del precio. Como el diagnóstico de un reingreso no tiene costo, si rechaza no paga nada (H2, H5).

![C3 Presupuesto de un reingreso no cubierto: wireframe y mockup](../assets/images/fig-134-c3-reingreso-no-cubierto.png)

*Figura 134. C3 Presupuesto de un reingreso no cubierto: wireframe y mockup.*

**Si el presupuesto venció**, el seguimiento dice «Vencido», deja de ofrecer el reenvío del enlace y explica qué puede pasar: el taller envía uno nuevo o el cliente recoge su equipo. La orden sigue en «Esperando aprobación» hasta que el técnico decida (H4, H9, US29).

![C2 Seguimiento con el presupuesto vencido: wireframe y mockup](../assets/images/fig-135-c2-presupuesto-vencido.png)

*Figura 135. C2 Seguimiento con el presupuesto vencido: wireframe y mockup.*

### 4.6.25 Cuentas, invitaciones y datos de contacto

**User stories:** US05, US21, US22, US25, US34, US38, US41.

Estas siete pantallas salieron de contrastar el diseño con el modelo del capítulo 5: cada una completa un escenario que tenía una acción sin destino. Reutilizan la estructura de las pantallas anteriores.

**El cliente que ya tiene cuenta** entra desde «Ya tengo cuenta» o desde el recuadro de A2. La pantalla recuerda que la cuenta es opcional y que con el código basta para seguir una reparación, así nadie queda bloqueado por no recordar su contraseña (H3, H9, escenario 4 de US34).

![C4 Inicio de sesión del cliente: wireframe y mockup](../assets/images/fig-136-c4-inicio-sesion.png)

*Figura 136. C4 Inicio de sesión del cliente: wireframe y mockup.*

Su menú de cuenta se abre desde sus iniciales, como una hoja inferior al alcance del pulgar, con dos acciones: cambiar la contraseña y cerrar sesión (ley de Fitts, escenario 3 de US21).

![C4 Mi cuenta: wireframe y mockup](../assets/images/fig-137-c4-mi-cuenta.png)

*Figura 137. C4 Mi cuenta: wireframe y mockup.*

**La persona invitada al taller** abre su enlace, ve quién la invitó y con qué rol, escribe su nombre y crea su contraseña. El correo viene escrito y no se puede cambiar, porque es el que recibió la invitación (H5, H6, escenario 1 de US22).

![A8 Aceptar la invitación: wireframe](../assets/images/fig-138-a8-aceptar-invitacion-wireframe.png)

*Figura 138. A8 Aceptar la invitación: wireframe.*

![A8 Aceptar la invitación: mockup](../assets/images/fig-139-a8-aceptar-invitacion-mockup.png)

*Figura 139. A8 Aceptar la invitación: mockup.*

**Si un dato de contacto está mal**, el personal lo corrige sin salir de la orden. El diálogo avisa que el enlace del presupuesto pendiente se enviará de nuevo: el que recibió el contacto equivocado deja de funcionar (H1, H5, escenario 4 de US05).

![A5 Diálogo: corregir datos del cliente: wireframe](../assets/images/fig-140-a5-corregir-datos-wireframe.png)

*Figura 140. A5 Diálogo: corregir datos del cliente: wireframe.*

![A5 Diálogo: corregir datos del cliente: mockup](../assets/images/fig-141-a5-corregir-datos-mockup.png)

*Figura 141. A5 Diálogo: corregir datos del cliente: mockup.*

**Si el cliente no usa correo ni WhatsApp**, la llamada del taller cuenta como un aviso de recojo. Se registra con fecha y resultado, y queda en el historial como prueba (H6, escenario 5 de US25).

![A5 Diálogo: registrar llamada: wireframe](../assets/images/fig-142-a5-registrar-llamada-wireframe.png)

*Figura 142. A5 Diálogo: registrar llamada: wireframe.*

![A5 Diálogo: registrar llamada: mockup](../assets/images/fig-143-a5-registrar-llamada-mockup.png)

*Figura 143. A5 Diálogo: registrar llamada: mockup.*

**El personal** abre el menú de su cuenta desde su nombre, en la barra superior de cualquier pantalla. «Cerrar sesión» está siempre a dos toques, lo que importa en un taller donde varias personas comparten la computadora (H3, escenario 3 de US21).

![A7 Menú de mi cuenta: wireframe](../assets/images/fig-144-a7-mi-cuenta-wireframe.png)

*Figura 144. A7 Menú de mi cuenta: wireframe.*

![A7 Menú de mi cuenta: mockup](../assets/images/fig-145-a7-mi-cuenta-mockup.png)

*Figura 145. A7 Menú de mi cuenta: mockup.*

Para cambiar la contraseña se pide la actual, así una sesión abierta y sin nadie delante no basta para quitarle la cuenta a su dueño. El diálogo avisa que las demás sesiones se cerrarán (H1, US41). El cliente usa el mismo formulario desde su menú de cuenta.

![A7 Diálogo: cambiar mi contraseña: wireframe](../assets/images/fig-146-a7-cambiar-contrasena-wireframe.png)

*Figura 146. A7 Diálogo: cambiar mi contraseña: wireframe.*

![A7 Diálogo: cambiar mi contraseña: mockup](../assets/images/fig-147-a7-cambiar-contrasena-mockup.png)

*Figura 147. A7 Diálogo: cambiar mi contraseña: mockup.*

## 4.7 Flujos de usuario y prototipo

Los *user flows* (flujos de usuario) muestran el recorrido de pantallas que sigue cada persona para cumplir su tarea principal. La Figura 148 es el flujo del taller desde que registra una orden hasta que entrega el equipo, y la Figura 149 el del cliente para seguir su reparación y aprobar el presupuesto.

```mermaid
flowchart TB
    subgraph R1["1. Registrar la orden"]
        direction LR
        A2["A2 Inicio de sesión"] --> A3["A3 Órdenes"] --> A41["A4 Paso 1: cliente y equipo"] --> A42["A4 Paso 2: estado de ingreso"] --> A43["A4 Paso 3: confirmación"]
    end
    subgraph R2["2. Diagnosticar y enviar el presupuesto"]
        direction LR
        A5R["A5 Recibida"] -->|"Iniciar"| A5D["A5 En diagnóstico"] -->|"Crear presupuesto"| A6["A6 Diagnóstico y presupuesto"] -->|"Enviar"| N1["N1 Aviso al cliente"]
    end
    subgraph R3["3. Reparar y entregar"]
        direction LR
        A5P["A5 En reparación"] -->|"Cambiar estado"| A5L["A5 Lista para recoger"] --> A5E["A5 Registrar entrega"] -.->|"vuelve con la falla"| A5G["A5 Reingreso por garantía"]
    end
    subgraph R4["Si no se repara"]
        direction LR
        A5V["A5 Por devolver"] --> A5X["A5 Registrar devolución"]
    end
    R1 -->|"Ver orden"| R2
    R2 -->|"El cliente aprueba"| R3
    R2 -.->|"rechaza, desiste o no tiene reparación"| R4
    R3 ~~~ R4
```

*Figura 148. Flujo del taller: de registrar la orden a entregar el equipo.*

```mermaid
flowchart TB
    N1["N1 Aviso por WhatsApp o correo"] -->|"enlace de aprobación"| C3["C3 Presupuesto"]
    N1 -->|"enlace de seguimiento"| C2["C2 Seguimiento"]
    QR["QR del comprobante"] --> C2
    C1["C1 Página del taller: código"] --> C2
    C3 -.->|"si hay repuesto alternativo o usado"| C3X["C3 Aceptar el repuesto"]
    C3X -->|"Aprobar"| C3C
    C3 -->|"Aprobar"| C3C["C3 Presupuesto aprobado"]
    C3 -->|"Rechazar"| C3B["C3 Confirmar rechazo"]
    C3C --> C2
    C2 -->|"ya respondido"| C3D["C3 Solo lectura"]
    C2 -->|"por responder"| R["Reenviarme el enlace"]
    L1["L1 Landing: Sigue tu reparación"] --> C2
    R --> N1
    C2 -.->|"opcional"| C4["C4 Mis reparaciones"]
```

*Figura 149. Flujo del cliente: seguir la reparación y aprobar el presupuesto.*

El presupuesto solo se puede aprobar o rechazar desde el enlace del aviso. Con el código o el QR se ve el estado, y si el presupuesto sigue pendiente se puede pedir que el enlace se reenvíe al contacto registrado (ES03, US27).

El cliente llega a su pantalla en un solo toque desde el aviso, sin crear cuenta ni escribir el código (hipótesis H5 del capítulo 2). El taller registra una orden completa en tres pasos.

**Prototipo navegable.** Un *user flow* es el diagrama de los pasos; el **prototipo navegable** (o *clickable prototype*) es la simulación que se puede tocar y que se comporta como la aplicación. El de FixTrack se construyó con el HTML de los mockups e incluye las 75 pantallas y los cuatro estados de la sección 4.6.24, con su modo claro y oscuro, agrupadas en nueve recorridos: tres del cliente y seis del taller. Los botones llevan a la pantalla siguiente o muestran un aviso cuando la acción no tiene pantalla propia, y al tocar fuera de un elemento interactivo se resaltan las zonas que se pueden tocar. Las pantallas del cliente y las del taller en celular se ven en un marco de celular, y las demás en uno de escritorio. Esta versión web está en el repositorio, en `design/prototype/`. Para usarla, se descarga el repositorio y se abre `index.html` en el navegador. Para verlo en línea, sin descargar nada, está el prototipo en Figma, que se enlaza a continuación y es el material para las pruebas de usabilidad que validan las hipótesis H1 a H8 (sección 2.2).

Los 75 mockups, los cuatro estados de la sección 4.6.24 y seis pantallas en modo oscuro también están en Figma como capas editables, para seguir diseñando sobre ellos en los próximos sprints. Están ordenados en tres secciones (Landing, App del taller y Vistas del cliente) y conectados en quince flujos navegables: ocho del cliente (aviso por WhatsApp, aviso por correo, consulta por código, repuesto alternativo, presupuesto vencido, equipo entregado, cuenta y taller no encontrado), cinco del taller en escritorio (de la landing a la orden, atender una orden, presupuesto vencido, equipo que nadie recogió y reingreso por garantía) y dos en celular (landing y órdenes del taller). El presupuesto con repuesto alternativo tiene además su estado con la casilla marcada. Los botones que en la app real abren otra aplicación (mapas, llamada, WhatsApp) o que no tienen pantalla propia (imprimir, descargar, invitar) muestran un aviso que lo explica. Las pantallas de carga pasan solas a la siguiente después de un segundo y medio.

- **Archivo de diseño:** https://www.figma.com/design/H65AQvu2edymNFGMKAOtxV
- **Prototipo en Figma:** [abrir los quince flujos navegables](https://www.figma.com/proto/H65AQvu2edymNFGMKAOtxV/FixTrack?page-id=0%3A1&node-id=57-8157&starting-point-node-id=57%3A8157&scaling=min-zoom&content-scaling=fixed&show-proto-sidebar=1). La barra lateral permite elegir el flujo.

**Videos del diseño.** Tres videos cortos muestran los recorridos sin tener que abrir el prototipo. Están en `design/prototype/videos/`:

| Video | Qué muestra | Duración |
|---|---|---|
| `fixtrack-flujo-cliente.mp4` | El cliente recibe el aviso, aprueba el presupuesto y sigue su reparación hasta recoger el equipo | 31 s |
| `fixtrack-flujo-taller.mp4` | El taller registra una orden, inicia el diagnóstico y envía el presupuesto | 41 s |
| `fixtrack-modo-claro-oscuro.mp4` | La landing y la aplicación en modo claro y oscuro | 36 s |

*Tabla 4.7. Videos del diseño.*

## 4.8 Evaluación heurística

Cada pantalla se revisó contra los principios de la sección 4.1, primero en el wireframe y después en el mockup. Cada problema se calificó con la escala de severidad de Nielsen: 0 (no es un problema), 1 (cosmético), 2 (menor), 3 (mayor) y 4 (catastrófico). Los de severidad 3 y 4 se corrigieron antes de cerrar el capítulo; en esta revisión también se corrigieron los de severidad 1 y 2. Los problemas 1 a 11 salieron de la revisión contra la sección 4.1, los 12 a 14 de la revisión del autor sobre los mockups, los 15 a 17 de la revisión de las pantallas de estados y celular contra el capítulo 3, los 18 a 26 de una primera revisión externa del informe, el prototipo y Figma, los 27 a 31 de una segunda, los 32 a 34 de una revisión del autor los 35 a 37 de otra revisión externa contra las user stories y los 38 a 49 de contrastar las pantallas con el modelo del capítulo 5.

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
| 19 | A3 y A5 en celular | En Figma, la barra inferior y las acciones fijas quedaban fuera de la pantalla, y «Nueva orden» llevaba a la versión de escritorio | H4, WCAG 2.4.11 | 3 | Barras dentro de la pantalla y los tres pasos de A4 en celular |
| 20 | A5 | «Cambiar estado», «Crear presupuesto adicional» y «Registrar entrega» aparecían en estados que el ciclo de vida no permite | H5, US09, US26 | 3 | Una vista por estado, cada una solo con sus acciones; «Esperando aprobación» no se elige a mano |
| 21 | A4 paso 1 | No se registraba el costo de diagnóstico, así que el cliente podía no conocerlo | H5, US06 | 3 | Campo con la opción de descontarlo; el costo se muestra en A5, A6, C3 y en la confirmación del rechazo |
| 22 | A6, C3 | No se podía marcar un repuesto como usado, ni pedía la aceptación expresa del repuesto alternativo | US13, US14 | 3 | Opción «Usado» en A6 y vista de C3 que exige aceptar el repuesto antes de aprobar |
| 23 | A4 paso 1 | El aviso de privacidad no decía responsable, plazo ni derechos, y no se pedía la aceptación de avisos por WhatsApp | NF04, US05, US30 | 3 | Aviso completo y dos casillas separadas |
| 24 | A3, A5, C2 | «En reparación» era gris en el taller y turquesa para el cliente; algunas fechas no coincidían entre A5 y los avisos | H4 | 2 | Un solo color e ícono por estado y la misma historia de fechas en todas las pantallas |
| 25 | A7 | La pestaña de perfil repetía los plazos, y sus textos no coincidían con los de la pestaña de plazos | H4 | 2 | Los plazos se muestran solo en su pestaña |
| 26 | A3, A8 y L1 | La lista decía 12 órdenes y mostraba 8, se podía invitar a un «Dueño», y los filtros y enlaces del pie medían menos de 44 px en celular | H4, H5, WCAG 2.5.8 | 2 | Totales reales, solo los roles que se pueden invitar y objetivos de al menos 44 px |
| 27 | A5 | No existía el detalle en «Recibido» ni «En diagnóstico», así que el primer presupuesto no se podía crear siguiendo la app | H1, US09, US13 | 4 | Vistas para ambos estados; A6 se abre desde «En diagnóstico» |
| 28 | A5, A8, C1, C3, C4, L1 | Escenarios sin pantalla: devolución, abandono, reingreso por garantía, desactivar cuentas, presupuesto vencido, verificar el correo, vincular una orden y «Sigue tu reparación» | Trazabilidad (regla 1) | 3 | 19 pantallas nuevas y la Tabla 4.9 para comprobar la cobertura |
| 29 | A6, C3 | «Se descuenta si apruebas» no aclaraba si se pagaba S/ 180 o S/ 150 | H2, H5 | 3 | «Si apruebas, pagas S/ 180.00 en total. El diagnóstico no se cobra aparte» |
| 30 | C2 por devolver | «Ver detalle» no abría el presupuesto rechazado | H1 | 2 | Vista de solo lectura con la fecha del rechazo |
| 31 | A5 en celular, A5 cambiar estado, C2 | Faltaba el costo de diagnóstico, una fecha no coincidía y se afirmaba que el enlace llegaba por dos canales | H4 | 1 | Dato agregado, fecha corregida y «WhatsApp o correo» |
| 32 | A1, A2 (todas sus variantes) | El panel era un color plano y oscuro que pesaba más que el formulario, y el acceso para clientes se confundía con el de registro | H8, H6 | 1 | Panel claro de vidrio acanalado que se une con el lado del formulario, y recuadro propio para clientes |
| 33 | Toda la aplicación | No había un modo para lugares con poca luz | H7 | 1 | Modo oscuro con selector junto al idioma y en Configuración (US40) |
| 34 | L1 | La landing tenía otro estilo y otra paleta oscura que la aplicación, y la portada mostraba un recuadro vacío de video | H4, H2 | 2 | Mismo estilo y paleta, demostración animada en la portada y video aparte que se reproduce al tocarlo |
| 35 | A5 Reingreso en diagnóstico | No se pedía el motivo de la decisión sobre la garantía, y las dos respuestas abrían la orden original, ya pagada y entregada | H1, trazabilidad (regla 1) | 3 | Campo obligatorio «Motivo de la decisión» y estados propios del reingreso (Figuras 130 a 133) |
| 36 | A6, C3 | El presupuesto de un reingreso no explicaba al cliente por qué debía pagar | H2, H9 | 3 | El motivo va primero en el presupuesto del cliente y se agregó al escenario 3 de US39 (Figura 134) |
| 37 | C3 vencido, C2 | «Volver al seguimiento» mostraba como «Pendiente» un presupuesto que acababa de verse «Vencido» | H4 | 2 | Estado «Vencido» en el seguimiento, sin el botón de reenvío (Figura 135) |
| 38 | A5, C2 y auditoría | La orden pasaba a «En reparación» un día después de la aprobación y a nombre del técnico, aunque aprobar la inicia en el mismo momento | H1, US14, TS04 | 3 | Misma fecha y hora, a nombre del cliente, en el historial, el seguimiento y la auditoría |
| 39 | N1 WhatsApp | El remitente era el taller, pero WhatsApp muestra el nombre del número que envía, que es de FixTrack | H2, H4 | 3 | Remitente FixTrack, el taller en el texto de cada mensaje y cómo dejar de recibirlos |
| 40 | A2, C4 | «Ya tengo cuenta» y «Entra a Mis reparaciones» no llevaban a ninguna pantalla de ingreso | H3, US34 | 3 | Inicio de sesión del cliente (Figura 136) |
| 41 | A8 | La persona invitada no tenía dónde aceptar la invitación | H3, US22 | 3 | Pantalla para crear su cuenta (Figuras 138 y 139) |
| 42 | C4, A5 | C4 decía «Pide al taller que lo actualice», pero el taller no podía corregir un teléfono o un correo | H9, US05 | 3 | Diálogo para corregir los datos (Figuras 140 y 141) |
| 43 | A5 | Un cliente sin correo ni WhatsApp nunca llegaba a los dos avisos que exige el abandono | US25 | 3 | «Registrar llamada» en los estados que esperan recojo (Figuras 142 y 143) |
| 44 | Toda la aplicación | No se podía cerrar sesión ni cambiar la contraseña desde ninguna pantalla | H3, US21, ASVS 6.2.2 y 7.4.4 | 3 | Menú de la cuenta y diálogo de contraseña (Figuras 137 y 144 a 147) |
| 45 | A7 plazos | El recordatorio y el abandono parecían editables, aunque US25 los fija | H5 | 2 | Se muestran como texto |
| 46 | A8 | Una invitación pendiente mostraba un nombre que el formulario no pide | H1 | 1 | «Lo escribe al aceptar» y acciones propias para la invitación |
| 47 | A5 entregada | Ofrecía cambiar el técnico de una orden cerrada | H5 | 1 | Se quitó la acción |
| 48 | A5 lista para recoger | El historial no mostraba «Recibido» | H4, US08 | 1 | Paso agregado |
| 49 | L1 | Las preguntas frecuentes decían que se puede asignar el rol de Dueño y que los mensajes quedan «listos para enviar» | H2, US22, US30 | 2 | Solo Recepcionista o Técnico, y avisos que FixTrack envía solo |

*Tabla 4.8. Problemas encontrados en la evaluación heurística y su corrección.*

**Contraste de los mockups.** Además de la revisión visual, se midió por código el contraste de cada texto de los 75 mockups y de los cuatro estados de la sección 4.6.24 contra su fondo, en modo claro y en modo oscuro, con la fórmula de WCAG. Todos los textos cumplen 4.5:1 (o 3:1 si son grandes). Las únicas excepciones son el separador decorativo del selector «ES | EN», las flechas de paginación deshabilitadas y las horas y el enlace de los mensajes en la imitación de WhatsApp (N1), que reproduce la interfaz de esa aplicación; WCAG no exige contraste a elementos decorativos ni deshabilitados.

**Limitación.** NN/g recomienda que la evaluación heurística la hagan varios evaluadores por separado, porque uno solo pasa por alto problemas (S57). Esta revisión la hicieron el autor y la IA que lo asiste, así que se complementa con las pruebas de usabilidad del prototipo (sección 4.7).

**Cobertura de las user stories.** La tabla se construyó con el campo «User stories» de cada pantalla.

| Story | Título | Secciones |
|---|---|---|
| US01 | Conocer la propuesta de valor | 4.4.1, 4.4.2 |
| US02 | Conocer los beneficios por segmento | 4.4.1, 4.4.2 |
| US03 | Acceder a la aplicación desde la landing | 4.4.1, 4.4.2, 4.5.3 |
| US04 | Cambiar el idioma de la landing | 4.4.1, 4.4.2 |
| US05 | Registrar cliente y equipo | 4.5.10, 4.5.13, 4.5.20, 4.6.25 |
| US06 | Crear orden de reparación | 4.5.10, 4.5.12, 4.5.13, 4.5.15 |
| US07 | Listar órdenes del taller | 4.5.6, 4.5.7, 4.5.8, 4.5.9 |
| US08 | Ver el detalle de una orden | 4.5.16, 4.5.17, 4.5.19, 4.5.21, 4.5.25, 4.5.28, 4.5.35, 4.5.36 |
| US09 | Actualizar el estado de una orden | 4.5.16, 4.5.17, 4.5.18, 4.5.21, 4.5.22, 4.5.23, 4.5.35, 4.5.36 |
| US10 | Asignar técnico a una orden | 4.5.6, 4.5.9, 4.5.16, 4.5.19 |
| US11 | Registrar la entrega del equipo | 4.5.22, 4.5.24, 4.5.25, 4.5.28, 4.5.29, 4.5.36, 4.6.8 |
| US12 | Registrar el diagnóstico | 4.5.17, 4.5.37 |
| US13 | Crear presupuesto | 4.5.17, 4.5.37, 4.6.10 |
| US14 | Aprobar presupuesto | 4.6.9, 4.6.10, 4.6.12, 4.6.13, 4.6.15, 4.6.24 |
| US15 | Rechazar presupuesto | 4.5.28, 4.6.7, 4.6.11, 4.6.14 |
| US16 | Consultar el estado con el código | 4.6.1, 4.6.3, 4.6.4, 4.6.5, 4.6.8, 4.6.13, 4.6.14, 4.6.24 |
| US17 | Acceder al seguimiento con QR | 4.6.3 |
| US18 | Recibir avisos por correo | 4.6.22 |
| US19 | Ver el historial de estados | 4.5.22, 4.6.3, 4.6.4, 4.6.6, 4.6.7, 4.6.8 |
| US20 | Registrar el taller | 4.5.1, 4.5.2 |
| US21 | Iniciar sesión | 4.5.3, 4.6.25 |
| US22 | Gestionar cuentas del personal | 4.5.42, 4.5.43, 4.5.44, 4.6.25 |
| US23 | Cambiar el idioma de la aplicación | 4.5.40 |
| US24 | Registrar el estado de ingreso del equipo | 4.5.11, 4.5.14 |
| US25 | Avisar y controlar el plazo de recojo | 4.5.22, 4.5.30, 4.5.31, 4.5.41, 4.6.6, 4.6.25 |
| US26 | Crear presupuesto adicional | 4.5.21, 4.5.37 |
| US27 | Reenviar el enlace de aprobación | 4.5.19, 4.6.4 |
| US28 | Registrar una aprobación presencial | 4.5.19, 4.5.32 |
| US29 | Emitir una nueva versión de un presupuesto vencido | 4.5.38, 4.6.15, 4.6.24 |
| US30 | Recibir avisos por WhatsApp | 4.6.21 |
| US31 | Configurar el perfil y los plazos del taller | 4.5.39, 4.5.41 |
| US32 | Ver la página pública del taller | 4.6.1, 4.6.2 |
| US33 | Regenerar el código de seguimiento | 4.5.20, 4.5.33 |
| US34 | Crear una cuenta de cliente | 4.6.16, 4.6.17, 4.6.25 |
| US35 | Ver mis reparaciones | 4.6.18, 4.6.20 |
| US36 | Vincular una orden a mi cuenta | 4.6.18, 4.6.19, 4.6.20 |
| US37 | Consultar la auditoría de una orden | 4.5.20, 4.5.34 |
| US38 | Restablecer la contraseña | 4.5.4, 4.5.5, 4.6.25 |
| US39 | Registrar un reingreso por garantía | 4.5.25, 4.5.26, 4.5.27, 4.6.24 |
| US40 | Cambiar entre modo claro y oscuro | 4.4.1, 4.4.2, 4.5.40, 4.6.23 |
| US41 | Cambiar mi contraseña | 4.6.25 |

*Tabla 4.9. Pantallas que cubren cada user story funcional.*
