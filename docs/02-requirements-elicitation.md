# Capítulo 2. Requirements Elicitation & Analysis

Este capítulo reúne lo que se sabe de los usuarios de FixTrack y de su problema antes de especificar los requisitos. *Requirements elicitation* significa «obtención de requisitos»: descubrir qué necesitan los usuarios; *analysis* es ordenar y priorizar lo encontrado.

## 2.1 Needfinding

El *needfinding* (búsqueda de necesidades) es el trabajo de descubrir las necesidades reales de los usuarios, incluidas las que ellos no dicen de forma explícita. En esta etapa se hizo con **fuentes secundarias**: la investigación documental del proyecto (normas, prensa, foros y software del rubro) y el análisis de la **voz del cliente**, es decir, los temas que los clientes repiten en foros, comunidades y prensa. Todavía no hubo entrevistas; por eso las personas de la sección 2.3 son **proto-personas** (personas construidas con hipótesis y evidencia secundaria) y sus supuestos se validan con las hipótesis de la sección 2.2.

### 2.1.1 Voz del cliente

No se reproducen nombres ni textos de usuarios; la evidencia está parafraseada.

| ID  | Tema                           | Evidencia (resumen)                                                                                                      | Fuentes             | Fuerza |
|-----|--------------------------------|--------------------------------------------------------------------------------------------------------------------------|---------------------|--------|
| C1  | Desconfianza por cambio de piezas | En foros peruanos se advierte sobre el «cambiazo»; Indecopi multó a un proveedor por cambiar piezas sin informarlo.    | S11, S14, S15, S17  | Alta   |
| C2  | Querer controlar el equipo     | El consejo más repetido es no perder de vista el equipo; una marca abrió en Lima un taller a la vista del cliente.       | S15, S24            | Media  |
| C3  | Espera sin información         | Casos de equipos retenidos varios días solo para el diagnóstico y de información errónea sobre la entrega.               | S17                 | Media  |
| C4  | Precio poco transparente       | Los foros recomiendan pedir el costo antes de autorizar y buscar una segunda opinión.                                    | S14, S15            | Media  |
| C5  | Daños durante la manipulación  | Usuarios describen equipos manipulados con descuido; los reingresos son frecuentes.                                      | S7, S16             | Media  |
| C6  | Riesgo sobre los datos del equipo | Un caso difundido muestra un robo de dinero desde un teléfono dejado desbloqueado en una reparación.                  | S18                 | Baja   |

### 2.1.2 Hallazgo principal

El dolor más documentado del cliente no es solo «no sé en qué estado está mi equipo», sino **no confiar en lo que el taller hace con él**: piezas, precio y manipulación (C1, C4, C5). Por eso FixTrack se enfoca en la **transparencia verificable**: estado de ingreso registrado, tipo de repuesto declarado, aprobación del presupuesto con constancia e historial de estados.

## 2.2 Hipótesis por validar

Una hipótesis es una suposición que se trata como cierta mientras se prueba. Se validan sin contacto previo con talleres: una encuesta corta a clientes (compañeros, familia, redes) y mensajes a talleres que publican su WhatsApp en Google Maps.

| ID | Hipótesis                                                          | Evidencia actual                               | Cómo validarla                         |
|----|--------------------------------------------------------------------|------------------------------------------------|----------------------------------------|
| H1 | El cliente llama varias veces por orden para preguntar el estado.  | Indirecta (C3)                                 | Encuesta a clientes; métrica M5        |
| H2 | El cliente desconfía del presupuesto y de las piezas usadas.       | Respaldada (C1, C4, S11)                       | Encuesta a clientes                    |
| H3 | Los talleres pequeños de Lima registran sus órdenes en papel.      | Indirecta: estudio en Honduras \[S19\]         | Mensaje o visita a 3 talleres          |
| H4 | El taller cobra el diagnóstico y lo descuenta si se aprueba.       | Respaldada en talleres formales \[S8\]         | Confirmar en talleres de galería       |
| H5 | El cliente prefiere consultar su orden sin crear una cuenta.       | Sin evidencia directa                          | Prueba de usabilidad con el prototipo  |
| H6 | El correo es un canal efectivo de aviso.                           | Débil: domina WhatsApp                         | Encuesta; por eso también hay avisos por WhatsApp |
| H7 | Los equipos que nadie recoge son un problema frecuente.            | Indirecta \[S8\]                               | Pregunta a talleres                    |
| H8 | Las herramientas existentes no se adaptan a talleres pequeños.     | Parcial: en inglés y desde 99 USD/mes \[S21\]  | Comparar con 3 talleres                |

## 2.3 User personas

Una *user persona* es un personaje ficticio que representa a un grupo de usuarios: sus metas, frustraciones y contexto. FixTrack tiene dos segmentos, el taller y su cliente. Las fichas se hicieron en UXPressia; las fotos son de la galería de la herramienta y las citas son ilustrativas.

**Jorge Huamán** representa al dueño y técnico de un taller pequeño de una galería del Centro de Lima. Su meta es registrar una orden en menos de un minuto y dejar de responder llamadas sobre el estado de los equipos.

![Ficha de la persona Jorge Huamán: datos, metas, cita, contexto, motivaciones, frustraciones y habilidades](../assets/images/fig-02-persona-jorge.png)

*Figura 2. User persona del segmento taller: Jorge Huamán.*

**Lucía Torres** representa al cliente que lleva su equipo a reparar. Hace casi todo desde el celular y quiere seguir su reparación sin crear una cuenta, recibir avisos por WhatsApp y aprobar el presupuesto viendo el tipo de repuesto.

![Ficha de la persona Lucía Torres: datos, metas, cita, contexto, motivaciones, frustraciones y habilidades](../assets/images/fig-03-persona-lucia.png)

*Figura 3. User persona del segmento cliente: Lucía Torres.*

## 2.4 Empathy maps

Un *empathy map* (mapa de empatía) resume qué ve, oye, dice, hace, piensa y siente una persona, junto con sus dolores (*pains*) y lo que espera ganar (*gains*). Sirve para ponerse en su lugar antes de diseñar. Se usó la plantilla de siete preguntas de UXPressia.

![Mapa de empatía de Jorge Huamán con las siete preguntas, dolores y ganancias](../assets/images/fig-04-empathy-jorge.png)

*Figura 4. Empathy map de Jorge Huamán.*

![Mapa de empatía de Lucía Torres con las siete preguntas, dolores y ganancias](../assets/images/fig-05-empathy-lucia.png)

*Figura 5. Empathy map de Lucía Torres.*

En ambos mapas aparece el mismo punto de fricción desde dos lados: Jorge pierde tiempo contestando el estado de los equipos y Lucía pierde tiempo preguntándolo. Los dos necesitan una constancia de lo aprobado.

## 2.5 As-is user journey map

Un *user journey map* (mapa del recorrido del usuario) muestra, etapa por etapa, lo que una persona hace, usa, piensa y siente para lograr un objetivo. El mapa *as-is* («tal como es») describe la situación actual, sin FixTrack.

**Escenario:** el celular de Lucía falla y lo lleva a un taller que trabaja con cuaderno y teléfono. La curva de emociones va de −2 (muy negativa) a +2 (muy positiva).

![As-is user journey map de Lucía Torres en seis etapas: búsqueda, entrega, diagnóstico, presupuesto, reparación y recojo](../assets/images/fig-06-journey-as-is.png)

*Figura 6. As-is user journey map de Lucía Torres.*

| Etapa       | Emoción | Problema principal                                  | Tema    |
|-------------|---------|-----------------------------------------------------|---------|
| Búsqueda    | −1      | No sabe en qué taller confiar                       | C1      |
| Entrega     | +1      | Solo recibe un papel; le piden la clave del equipo  | C6      |
| Diagnóstico | −2      | Días sin noticias                                   | C3      |
| Presupuesto | −2      | Precio por teléfono, sin detalle ni constancia      | C1, C4  |
| Reparación  | −1      | Plazos que cambian                                  | C3      |
| Recojo      | +1      | El monto o las piezas no coinciden con lo acordado  | C1, C4  |

Los puntos más bajos están en **Diagnóstico** y **Presupuesto**: son los momentos en que Lucía depende por completo del taller y no tiene información ni constancia. Ahí se concentran las oportunidades de FixTrack. El mapa *to-be* (situación deseada) está en la sección 3.1, al inicio de la especificación de requisitos.

## 2.6 Diagrama de Ishikawa

El diagrama de Ishikawa, también llamado de causa y efecto o de espina de pescado, ubica el problema en la cabeza y agrupa sus posibles causas en espinas por categoría. Se adaptaron las categorías clásicas de las «6M» a un servicio: Método, Personas, Tecnología, Información, Comunicación y Entorno.

![Diagrama de Ishikawa con el problema a la derecha y seis categorías de causas en las espinas](../assets/images/fig-07-ishikawa.png)

*Figura 7. Diagrama de Ishikawa del problema central.*

| Categoría    | Causas                                                                              | Respaldo            |
|--------------|-------------------------------------------------------------------------------------|---------------------|
| Método       | Órdenes en cuaderno; presupuesto aprobado solo por llamada; sin estados definidos   | S19, C4             |
| Personas     | El técnico atiende y repara a la vez; tiempo perdido en llamadas; sin pautas de atención | S15, H1        |
| Tecnología   | Sin sistema de seguimiento; software del mercado caro o complejo; WhatsApp personal como único canal | S19, S21 |
| Información  | Comprobante de papel que se pierde; sin historial; sin constancia del monto aprobado | S12, C1, C4        |
| Comunicación | El cliente no recibe avisos; llama varias veces al día; plazos que cambian sin aviso | C3, H1             |
| Entorno      | Galerías con mucha competencia; desconfianza por cambio de piezas; cliente que depende de su celular | S4, C1, S3 |

Cada causa se ataca con una funcionalidad del backlog (capítulo 3): la orden digital con código y QR, los estados visibles en línea, la aprobación del presupuesto con constancia, los avisos por correo y WhatsApp, y el historial de la orden.
