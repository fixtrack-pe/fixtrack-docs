# Capítulo 3. Requirements Specification

Este capítulo convierte lo aprendido en el capítulo 2 en requisitos verificables: el recorrido deseado, el lenguaje del dominio, el ciclo de vida de la orden y el product backlog completo.

## 3.1 To-be user journey map

El mapa *to-be* («como debería ser») describe el mismo recorrido con FixTrack. Mantiene las seis etapas del as-is (sección 2.5) para poder comparar los dos mapas, una comparación que se conoce como análisis de brechas \[S55\]. Las filas «Riesgos pendientes» y «Solución en FixTrack» reemplazan a los puntos de dolor y oportunidades del as-is.

Los óvalos turquesa marcan los **momentos de la verdad**: los puntos del recorrido en los que el cliente se forma una opinión del servicio \[S56\]. Se marcaron donde FixTrack cambia más la experiencia respecto al as-is, como recomienda el análisis de un journey map \[S54\]; la leyenda va debajo del mapa.

![To-be user journey map de Lucía Torres con FixTrack, con los momentos de la verdad marcados con óvalos](../assets/images/fig-08-to-be-journey.png)

*Figura 8. To-be user journey map de Lucía Torres con FixTrack.*

| Etapa       | As-is | To-be | Qué cambia con FixTrack                                    |
|-------------|-------|-------|------------------------------------------------------------|
| Búsqueda    | −1    | 0     | El taller muestra que ofrece seguimiento en línea           |
| Entrega     | +1    | +1    | Orden digital con código y QR, por WhatsApp y correo        |
| Diagnóstico | −2    | +1    | Consulta el estado sin llamar ni crear una cuenta           |
| Presupuesto | −2    | +1    | Ve el repuesto y el monto, y aprueba en línea con registro  |
| Reparación  | −1    | +1    | Recibe un correo en cada cambio de estado (US18) y un WhatsApp en los momentos importantes (US30) |
| Recojo      | +1    | +2    | Paga el monto aprobado; el historial queda en la orden      |

Los riesgos que siguen después de FixTrack (diagnóstico lento, falta de repuestos, presupuesto que vence a los 7 días sin respuesta) no dependen del sistema, pero el cliente ahora los ve a tiempo.

Cada solución del mapa corresponde a user stories del backlog de este capítulo.

## 3.2 Lenguaje ubicuo

El *ubiquitous language* (lenguaje ubicuo) es el vocabulario común del dominio que usan por igual el autor, el código, el API y la base de datos. Cada término significa una sola cosa en todo el proyecto. El nombre en inglés es el que aparece en el código.

| Término | En español | Significado |
|---|---|---|
| Repair Shop (tenant) | Taller | Negocio que se registra en FixTrack. Es el *tenant* (inquilino): dueño de sus órdenes, clientes, personal y configuración. Sus datos están aislados de los demás talleres. |
| Shop Slug | Dirección pública | Nombre corto y único del taller en la URL de su página pública (`fixtrack.pe/electro-lima`). |
| Shop Settings | Configuración del taller | Valores por defecto: vigencia del presupuesto (7 días), plazo de recojo (15 días), garantía (90 días), logo, horario y canales de aviso activos. |
| Staff Member | Personal | Usuario de un taller con rol Owner (dueño), Receptionist (recepcionista) o Technician (técnico). Pertenece a un solo taller. |
| Staff Invitation | Invitación del personal | Enlace de un solo uso, válido por 7 días, con el que una persona crea su cuenta en el taller con el rol que eligió el dueño. |
| Customer | Cliente del taller | Registro del cliente dentro de un taller (nombre, teléfono, correo). Cada taller tiene sus propios clientes. |
| Customer Account | Cuenta del cliente | Cuenta global y opcional de una persona. Agrupa sus órdenes de todos los talleres, vinculadas por su correo verificado o por código. |
| Privacy Notice | Aviso de tratamiento de datos | Información previa sobre finalidad, responsable, plazo y derechos (Ley 29733, art. 18). |
| Device | Equipo | Celular o laptop: tipo, marca, modelo y número de serie o IMEI. |
| Intake Condition | Estado de ingreso | Descripción y fotos del estado físico al recibir el equipo. No se modifica; solo admite notas nuevas. |
| Repair Order | Orden de reparación | Ingreso de un equipo al taller, con estado, código de seguimiento, estado de ingreso e historial. |
| Order Status | Estado de la orden | Received, In Diagnosis, Awaiting Approval, In Repair, Ready for Pickup, Delivered, Ready for Return, Returned Unrepaired, Abandoned (sección 3.3). |
| Diagnosis / Diagnosis Fee | Diagnóstico / costo de diagnóstico | Causa de la falla según el técnico; monto informado al ingreso, que puede ser cero o descontarse si se aprueba la reparación. |
| Quote / Quote Item / Part Type | Presupuesto / ítem / tipo de repuesto | Propuesta de costo con versión y vigencia. Empieza como borrador, que solo ve el taller. Sus ítems son de mano de obra o de repuesto; el repuesto es original, alternativo o usado. |
| Additional Quote | Presupuesto adicional | Presupuesto por una falla nueva encontrada durante la reparación. No reemplaza al aprobado. |
| Approval Link / In-person Approval | Enlace de aprobación / aprobación presencial | El enlace es de un solo uso, está ligado a una versión del presupuesto y a un canal (correo o WhatsApp), y vence con esa versión; al usar uno, los demás dejan de valer. La aprobación presencial es la respuesta registrada en el mostrador con la firma del cliente. |
| Tracking Code | Código de seguimiento | 13 caracteres aleatorios en Crockford Base32 (`XXXX-XXXX-XXXXX`, 65 bits). Vence 30 días después del fin de la garantía o, si la orden se cerró sin garantía, 30 días después de su cierre. Se puede regenerar. |
| Notification Channel | Canal de aviso | Correo o WhatsApp. WhatsApp solo si el cliente lo aceptó. |
| Outbox Message | Aviso en bandeja de salida | Aviso guardado en la misma transacción que el evento que lo origina y enviado después por un proceso en segundo plano, para que no se pierda ninguno. |
| Pickup Deadline / Warranty | Plazo de recojo / garantía | Días para recoger el equipo tras el aviso; días de cobertura desde la entrega. |
| Handover | Constancia de entrega | Quién recogió el equipo, quién lo entregó, cuándo y cuánto se cobró, en una entrega o en una devolución. |
| Warranty Return | Reingreso por garantía | Orden nueva, vinculada a una ya entregada, para atender una falla dentro del plazo de garantía. |
| Audit Log | Registro de auditoría | Registro de solo inserción: quién, qué, cuándo, desde dónde y por qué canal. |

## 3.3 Ciclo de vida de la orden de reparación

La orden y el presupuesto tienen ciclos de vida separados. «Rechazado» es un estado del presupuesto, no de la orden: si el cliente rechaza, la orden pasa a «Por devolver». Un presupuesto adicional es distinto: si se rechaza o vence, la orden vuelve a «En reparación» con el trabajo ya aprobado (US26). El dominio rechaza cualquier transición que no esté en los diagramas (US09, TS02).

La orden puede llegar a «Por devolver» desde cualquier etapa anterior a «Listo para recoger»: porque el cliente desiste antes de recibir el presupuesto, porque lo rechaza o lo deja vencer, o porque el equipo no se puede reparar, ya sea en el diagnóstico o a mitad de la reparación. En todos los casos queda registrado el motivo. Un reingreso por garantía es una orden nueva vinculada a la original, que no cambia de estado; si la garantía cubre la falla, la orden nueva pasa del diagnóstico a la reparación sin presupuesto (US39).

```mermaid
stateDiagram-v2
    state "Recibido (Received)" as R
    state "En diagnóstico (In Diagnosis)" as D
    state "Esperando aprobación (Awaiting Approval)" as W
    state "En reparación (In Repair)" as IR
    state "Listo para recoger (Ready for Pickup)" as L
    state "Entregado (Delivered)" as E
    state "Por devolver (Ready for Return)" as PD
    state "Devuelto sin reparar (Returned Unrepaired)" as DS
    state "Abandonado (Abandoned)" as A
    [*] --> R
    R --> D: inicia diagnóstico
    D --> W: envía presupuesto
    W --> IR: aprueba, o no aprueba el adicional (US26)
    IR --> W: presupuesto adicional (US26)
    IR --> L: termina
    L --> E: entrega
    R --> PD: el cliente desiste
    D --> PD: irreparable, o el cliente desiste
    D --> IR: falla cubierta por garantía (US39)
    IR --> PD: no se pudo completar
    W --> PD: rechazo, o vencido sin nueva versión (US29)
    PD --> DS: devuelve
    L --> A: 30 días y 2 avisos
    PD --> A: 30 días y 2 avisos
    E --> [*]
    DS --> [*]
```

*Figura 9. Estados de la orden de reparación.*

```mermaid
stateDiagram-v2
    direction LR
    state "Borrador (Draft)" as DR
    state "Pendiente (Pending)" as P
    state "Aprobado (Approved)" as AP
    state "Rechazado (Rejected)" as RJ
    state "Vencido (Expired)" as EX
    state "Reemplazado (Superseded)" as SU
    [*] --> DR
    DR --> P: envía
    P --> AP: cliente aprueba
    P --> RJ: cliente rechaza
    P --> EX: pasa la vigencia
    P --> SU: nueva versión (US29)
    EX --> SU: nueva versión (US29)
```

*Figura 10. Estados del presupuesto.*

Todo presupuesto empieza como **borrador**: solo lo ve el taller y se puede editar (US13). Al enviarlo queda «Pendiente», empieza su vigencia y sus ítems ya no cambian; para corregirlo se envía una nueva versión (US29).

Un presupuesto **vence** cuando pasa su vigencia (7 días por defecto, configurable por taller) sin que el cliente responda: queda «Vencido» y ya no se puede aprobar. El técnico decide entonces emitir una nueva versión (US29), que deja la anterior como «Reemplazado», o enviar la orden a «Por devolver»; si el que vence es un presupuesto adicional, la orden vuelve sola a «En reparación». Un presupuesto «Aprobado» no se puede modificar (ES07).

Cada story sigue el patrón *Como [rol], quiero [acción], para [beneficio]* y tiene al menos dos escenarios *Dado que [contexto], cuando [acción], entonces [resultado]* (el formato *Given-When-Then* de los criterios de aceptación). **SP** son los *story points*: una estimación relativa del esfuerzo en escala de Fibonacci (1, 2, 3, 5). Cada story indica su clave en Jira, su épica y el sprint en que se construye.

## 3.4 User stories funcionales

Describen *qué hace* el sistema para cada usuario: visitante, cliente, recepcionista, técnico y dueño.

**41 stories · 114 story points.**

### 3.4.1 EP01 · Landing Page

#### US01 · Conocer la propuesta de valor

`FT-88` · EP01 · **2 SP** · Sprint 9 · Jira: *US01 View value proposition*

**Como** visitante, **quiero** conocer qué es FixTrack y qué problema resuelve, **para** decidir si me interesa.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el visitante ingresa al sitio | se carga la página principal | el sitio presenta el nombre del producto, su propuesta de valor, una demostración animada del seguimiento, una descripción breve del servicio y un video que se reproduce al tocarlo |
| 2 | el visitante usa un celular | ingresa al sitio | el contenido se adapta al ancho de su pantalla sin perder información ni desbordarse |

#### US02 · Conocer los beneficios por segmento

`FT-89` · EP01 · **2 SP** · Sprint 9 · Jira: *US02 View benefits by segment*

**Como** visitante del segmento talleres o clientes, **quiero** ver los beneficios dirigidos a mi segmento, **para** entender cómo me ayuda el producto.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el visitante pertenece al segmento talleres | consulta la sección de beneficios | el sitio presenta el registro de órdenes con constancia, la reducción de llamadas y la página pública del taller |
| 2 | el visitante pertenece al segmento clientes | consulta la sección de beneficios | el sitio presenta el seguimiento en línea, el detalle de repuestos, la aprobación con un toque y los avisos por WhatsApp |

#### US03 · Acceder a la aplicación desde la landing

`FT-90` · EP01 · **2 SP** · Sprint 9 · Jira: *US03 Call to action to web app*

**Como** visitante, **quiero** entrar a la aplicación desde el sitio, **para** registrar mi taller, seguir mi reparación o iniciar sesión.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el visitante es dueño de un taller | elige «Registra tu taller» | el sitio lo dirige al registro de talleres |
| 2 | el visitante tiene un código de seguimiento | elige «Sigue tu reparación» e ingresa el código | el sitio lo dirige a la vista de seguimiento de esa orden |
| 3 | el visitante ya tiene cuenta | elige «Inicia sesión» | el sitio lo dirige al inicio de sesión del personal o del cliente |

#### US04 · Cambiar el idioma de la landing

`FT-91` · EP01 · **1 SP** · Sprint 9 · Jira: *US04 Switch landing language*

**Como** visitante, **quiero** ver el sitio en inglés o en español, **para** leerlo en el idioma que prefiero.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el visitante entra por primera vez | carga el sitio | se presenta en el idioma de su navegador y, si no es inglés ni español, en español |
| 2 | el sitio se muestra en un idioma | el visitante selecciona el otro | todos los textos se presentan en el idioma elegido |
| 3 | el visitante eligió un idioma | navega entre secciones o vuelve otro día | el sitio mantiene el idioma elegido |

### 3.4.2 EP02 · Repair Order Management

#### US05 · Registrar cliente y equipo

`FT-28` · EP02 · **3 SP** · Sprint 2 · Jira: *US05 Register customer and device*

**Como** recepcionista, **quiero** registrar los datos del cliente y de su equipo, **para** identificar a quién pertenece cada equipo que ingresa al taller.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el cliente no está registrado en el taller | el recepcionista ingresa nombre, teléfono, correo opcional y el tipo, marca, modelo y número de serie o IMEI del equipo | el sistema guarda al cliente y su equipo dentro del taller del recepcionista |
| 2 | se registran datos de contacto | se guarda el registro | el sistema muestra el aviso de tratamiento de datos (finalidad, responsable, plazo y derechos) y registra la fecha en que fue informado; la aceptación de avisos por WhatsApp y el consentimiento promocional se guardan por separado y son opcionales |
| 3 | ya existe un cliente del taller con el mismo correo o, si no tiene correo, con el mismo teléfono | el recepcionista registra un nuevo equipo | el sistema asocia el equipo al cliente existente sin duplicarlo |
| 4 | el nombre, teléfono o correo de un cliente es incorrecto o cambió | el personal lo corrige | el sistema guarda el cambio y lo registra en la auditoría; si hay un presupuesto por responder, envía un enlace nuevo al contacto corregido y anula los anteriores |

#### US06 · Crear orden de reparación

`FT-29` · EP02 · **5 SP** · Sprint 2 · Jira: *US06 Create repair order*

**Como** recepcionista, **quiero** crear una orden de reparación con la falla reportada, **para** iniciar la atención del equipo y entregar un código de seguimiento al cliente.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el cliente y el equipo están registrados | el recepcionista crea la orden con la falla reportada, los accesorios, el costo de diagnóstico (que puede ser cero) y si deja de cobrarse aparte cuando el cliente aprueba el presupuesto | el sistema registra la orden en «Recibido», genera un código de seguimiento único y su QR |
| 2 | el equipo ya tiene una orden activa | el recepcionista intenta crear otra orden para ese equipo | el sistema rechaza la operación e informa que ya existe una orden en curso |
| 3 | la orden fue creada | el cliente tiene correo o WhatsApp registrado | el sistema le envía el código y el enlace de seguimiento por esos canales |

#### US24 · Registrar el estado de ingreso del equipo

`FT-30` · EP02 · **3 SP** · Sprint 2 · Jira: *US24 Register intake condition*

**Como** recepcionista, **quiero** registrar el estado físico del equipo con fotos al recibirlo, **para** tener constancia de los daños previos ante cualquier reclamo.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden está en «Recibido» | el recepcionista adjunta hasta 6 fotos y describe los daños visibles | el sistema guarda el estado de ingreso con fecha y responsable |
| 2 | el cliente tiene observaciones sobre su equipo | el recepcionista las registra | quedan asociadas al estado de ingreso |
| 3 | el estado de ingreso fue registrado | un usuario intenta modificarlo | el sistema solo permite agregar notas nuevas y conserva el registro original |

#### US07 · Listar órdenes del taller

`FT-37` · EP02 · **3 SP** · Sprint 3 · Jira: *US07 List repair orders*

**Como** recepcionista o técnico, **quiero** ver las órdenes de mi taller y filtrarlas por estado, **para** saber qué equipos requieren atención.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el taller tiene órdenes | el usuario consulta las órdenes | el sistema presenta solo las órdenes de su taller con código, cliente, equipo, estado y técnico asignado |
| 2 | el usuario selecciona un estado o escribe un texto de búsqueda | aplica el filtro | el sistema presenta solo las órdenes que coinciden, paginadas de 20 en 20 |
| 3 | el taller no tiene órdenes | el usuario consulta las órdenes | el sistema informa que aún no hay órdenes y ofrece crear la primera |

#### US08 · Ver el detalle de una orden

`FT-38` · EP02 · **2 SP** · Sprint 3 · Jira: *US08 View repair order detail*

**Como** recepcionista o técnico, **quiero** ver el detalle de una orden, **para** conocer la falla, el equipo, el cliente y lo ocurrido hasta el momento.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden pertenece a mi taller | consulto su detalle | el sistema presenta cliente, equipo, estado de ingreso, falla, presupuestos e historial |
| 2 | la orden pertenece a otro taller | intento consultarla | el sistema responde que la orden no existe, sin revelar que pertenece a otro taller (ES09) |

#### US09 · Actualizar el estado de una orden

`FT-39` · EP02 · **5 SP** · Sprint 3 · Jira: *US09 Update repair order status*

**Como** técnico, **quiero** actualizar el estado de una orden, **para** reflejar el avance real de la reparación.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden está en «Recibido» | el técnico inicia el diagnóstico | la orden pasa a «En diagnóstico» y el cambio queda en el historial con fecha y responsable |
| 2 | la orden está en «En reparación» | el técnico termina el trabajo | la orden pasa a «Listo para recoger» |
| 3 | el equipo es técnicamente irreparable | el técnico lo registra durante el diagnóstico | la orden pasa a «Por devolver» con el motivo |
| 4 | la orden está en «En reparación» y la reparación no se puede completar | el técnico lo registra con el motivo | la orden pasa a «Por devolver» y la reparación aprobada no se cobra |
| 5 | la orden está en «Recibido» o «En diagnóstico» y el cliente desiste | el taller registra el desistimiento | la orden pasa a «Por devolver» con el motivo |
| 6 | la transición no está permitida en el diagrama de estados | el técnico intenta aplicarla | el sistema la rechaza e indica el motivo |

#### US10 · Asignar técnico a una orden

`FT-67` · EP02 · **2 SP** · Sprint 6 · Jira: *US10 Assign technician*

**Como** recepcionista o dueño, **quiero** asignar un técnico a una orden, **para** que quede claro quién es responsable del equipo.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden no tiene técnico | asigno a un técnico activo de mi taller, o al dueño si también repara | la orden queda asociada a esa persona |
| 2 | la orden ya tiene técnico | asigno otro | el sistema reemplaza la asignación y registra el cambio en el historial |

#### US11 · Registrar la entrega del equipo

`FT-65` · EP02 · **3 SP** · Sprint 6 · Jira: *US11 Register device delivery*

**Como** recepcionista, **quiero** registrar la entrega del equipo al cliente, **para** cerrar la orden con constancia y con su garantía.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden está en «Listo para recoger» | registro quién recoge, el monto cobrado y los días de garantía (por defecto, los del presupuesto aprobado; si no hay, los del taller) | la orden pasa a «Entregado», queda la constancia de la entrega y se calcula la fecha de fin de garantía |
| 2 | la orden está en «Por devolver» | registro la devolución | la orden pasa a «Devuelto sin reparar» y solo queda como cobro el diagnóstico informado, si el diagnóstico llegó a iniciarse |
| 3 | la orden está en «En reparación» | intento registrar la entrega | el sistema rechaza la operación |

#### US33 · Regenerar el código de seguimiento

`FT-73` · EP02 · **2 SP** · Sprint 7 · Jira: *US33 Regenerate tracking code*

**Como** recepcionista o dueño, **quiero** regenerar el código de seguimiento de una orden, **para** invalidar un código que el cliente perdió o compartió por error.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden está activa o en garantía | regenero su código | el sistema emite un código y QR nuevos, el anterior deja de funcionar y el cambio queda en la auditoría |
| 2 | el cliente tiene correo o WhatsApp | se regenera el código | el sistema le envía el código nuevo por esos canales |

#### US39 · Registrar un reingreso por garantía

`FT-98` · EP02 · **3 SP** · Sprint 8 · Jira: *US39 Register warranty return*

**Como** recepcionista, **quiero** registrar el reingreso de un equipo que sigue en garantía, **para** atender el reclamo sin cobrarle de nuevo al cliente ni perder la relación con la reparación original.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden está en «Entregado» y su garantía está vigente | registro el reingreso con la falla reportada | el sistema crea una orden nueva en «Recibido», vinculada a la original y con costo de diagnóstico cero |
| 2 | la orden es un reingreso y está en «En diagnóstico» | el técnico confirma que la garantía cubre la falla | la orden pasa a «En reparación» sin presupuesto y el motivo queda en el historial |
| 3 | la orden es un reingreso y está en «En diagnóstico» | el técnico registra con su motivo que la garantía no cubre la falla | la reparación sigue el flujo normal, requiere un presupuesto aprobado y el cliente ve el motivo en su presupuesto |
| 4 | la garantía ya venció | intento registrar el reingreso | el sistema lo rechaza y ofrece crear una orden normal |
| 5 | el reingreso se reparó, con o sin costo | registro su entrega (US11) | el equipo recibe una garantía nueva, como en cualquier entrega |

### 3.4.3 EP03 · Quotes & Approvals

#### US12 · Registrar el diagnóstico

`FT-46` · EP03 · **2 SP** · Sprint 4 · Jira: *US12 Register diagnosis*

**Como** técnico, **quiero** registrar el diagnóstico del equipo, **para** dejar constancia de la causa de la falla.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden está en «En diagnóstico» | registro la causa encontrada | el diagnóstico queda asociado a la orden con fecha y responsable |
| 2 | la orden no está en «En diagnóstico» | intento registrar un diagnóstico | el sistema rechaza la operación |

#### US13 · Crear presupuesto

`FT-47` · EP03 · **5 SP** · Sprint 4 · Jira: *US13 Create quote*

**Como** técnico, **quiero** crear un presupuesto con el detalle de repuestos y mano de obra, **para** que el cliente conozca el costo y el tipo de repuesto antes de la reparación.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden tiene diagnóstico | registro los ítems con descripción, precio y, en los repuestos, su tipo (original, alternativo o usado) | el sistema calcula el total, fija la vigencia configurada por el taller (7 días por defecto) y la orden pasa a «Esperando aprobación» |
| 2 | el presupuesto incluye repuestos alternativos o usados | se envía al cliente | esos ítems se muestran destacados y requieren su aceptación expresa |
| 3 | el presupuesto no tiene ítems o un ítem tiene precio cero o negativo | intento enviarlo | el sistema rechaza la operación |
| 4 | aún no termino el presupuesto | lo guardo como borrador | queda en «Borrador» y puedo editarlo hasta enviarlo; el cliente no lo ve ni recibe avisos, y la orden no cambia de estado |

#### US26 · Crear presupuesto adicional

`FT-64` · EP03 · **3 SP** · Sprint 6 · Jira: *US26 Create additional quote*

**Como** técnico, **quiero** enviar un presupuesto adicional cuando aparece una falla nueva durante la reparación, **para** no cobrar nada que el cliente no haya autorizado.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden está en «En reparación» | creo un presupuesto adicional | la orden vuelve a «Esperando aprobación» y el presupuesto aprobado anterior se conserva |
| 2 | el cliente rechaza el presupuesto adicional | se registra la respuesta | la orden vuelve a «En reparación» solo con el trabajo ya aprobado |
| 3 | el presupuesto adicional sigue sin respuesta | termina su vigencia | queda «Vencido», se avisa al técnico y la orden vuelve a «En reparación» solo con el trabajo ya aprobado |

#### US14 · Aprobar presupuesto

`FT-50` · EP03 · **3 SP** · Sprint 4 · Jira: *US14 Approve quote*

**Como** cliente, **quiero** aprobar el presupuesto desde el enlace que recibo por correo o WhatsApp, **para** que el técnico empiece a trabajar sin tener que llamar al taller.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | abro un enlace de aprobación vigente | apruebo el presupuesto | la orden pasa a «En reparación» y queda registrada la versión, el total, la fecha, el canal y la aceptación de los repuestos no originales |
| 2 | el presupuesto venció o fue reemplazado | abro su enlace | el sistema muestra el detalle en solo lectura, no acepta respuestas e indica que el taller puede enviarme una nueva versión (US29) |
| 3 | el presupuesto ya fue respondido | abro su enlace otra vez | el sistema muestra el detalle en solo lectura con la respuesta registrada, que ya no puedo cambiar |

#### US15 · Rechazar presupuesto

`FT-51` · EP03 · **3 SP** · Sprint 4 · Jira: *US15 Reject quote*

**Como** cliente, **quiero** rechazar el presupuesto desde el enlace, **para** recoger mi equipo sin que se realice la reparación.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | abro un enlace de aprobación vigente | rechazo el presupuesto | el presupuesto pasa a «Rechazado», la orden pasa a «Por devolver» y queda registrada la fecha |
| 2 | el presupuesto ya fue aprobado | intento rechazarlo | el sistema rechaza la acción |

#### US27 · Reenviar el enlace de aprobación

`FT-59` · EP03 · **2 SP** · Sprint 5 · Jira: *US27 Resend approval link*

**Como** cliente o recepcionista, **quiero** reenviar el enlace de aprobación, **para** responder un presupuesto vigente aunque el mensaje se haya perdido.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el presupuesto está pendiente y vigente | se pide el reenvío desde el seguimiento o desde el mostrador | el sistema envía un enlace nuevo solo al correo o WhatsApp registrado en la orden, y los anteriores dejan de valer |
| 2 | el presupuesto venció o ya fue respondido | se pide el reenvío | el sistema no envía nada e indica el motivo |
| 3 | se pidieron 3 reenvíos en la última hora | se pide otro | el sistema lo rechaza hasta que pase la hora (ES11) |

#### US28 · Registrar una aprobación presencial

`FT-62` · EP03 · **3 SP** · Sprint 6 · Jira: *US28 Register in-person approval*

**Como** recepcionista, **quiero** registrar en el mostrador la aprobación o el rechazo del presupuesto, **para** atender a clientes sin correo ni WhatsApp o que prefieren responder en persona.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el cliente está en el mostrador y el presupuesto está vigente | aprueba o rechaza | registro la respuesta con su firma en pantalla o la foto del documento firmado |
| 2 | el presupuesto incluye repuestos no originales | el cliente aprueba en persona | la firma cubre expresamente esos ítems, como exige el art. 23.1 del Código del Consumidor |
| 3 | se confirma una respuesta presencial | se guarda | la auditoría registra el canal «presencial», el recepcionista, la fecha, la versión y el total |

#### US29 · Emitir una nueva versión de un presupuesto vencido

`FT-63` · EP03 · **2 SP** · Sprint 6 · Jira: *US29 Reissue expired quote*

**Como** técnico, **quiero** emitir una nueva versión de un presupuesto que venció sin respuesta, **para** dar otra oportunidad al cliente sin perder el historial.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el presupuesto venció y la orden sigue en «Esperando aprobación» | emito una nueva versión con los mismos o nuevos ítems | la versión anterior queda «Reemplazado», la nueva tiene vigencia completa y se envía al cliente |
| 2 | el presupuesto venció y el cliente no responde | decido no reenviarlo | marco la orden como «Por devolver» con el motivo «presupuesto vencido» |
| 3 | el presupuesto sigue pendiente y debo corregirlo | envío una nueva versión | la anterior queda «Reemplazado», sus enlaces dejan de valer y el cliente recibe la nueva |

### 3.4.4 EP04 · Tracking & Notifications

#### US16 · Consultar el estado con el código

`FT-41` · EP04 · **3 SP** · Sprint 3 · Jira: *US16 Track order by code*

**Como** cliente, **quiero** consultar el estado de mi reparación con mi código o QR, **para** saber cómo va mi equipo sin crear una cuenta.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el código es válido | lo consulto | el sistema presenta el logo y datos del taller, el estado actual, el equipo, el total vigente (la suma de los presupuestos aprobados o, si no hay ninguno, el total del último enviado), la última actualización y, si aplica, la garantía |
| 2 | el código no existe o venció (30 días después del fin de la garantía o, si no hubo garantía, del cierre de la orden) | lo consulto | el sistema informa que no encuentra una orden con ese código |
| 3 | el código es válido | se presenta el seguimiento | la vista no incluye correo, teléfono ni nombre completo del cliente |

#### US17 · Acceder al seguimiento con QR

`FT-43` · EP04 · **2 SP** · Sprint 3 · Jira: *US17 Access tracking by QR*

**Como** cliente, **quiero** abrir el seguimiento escaneando el QR del ticket, **para** no tener que escribir el código.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden tiene un QR | lo escaneo | accedo directamente al seguimiento de mi orden |
| 2 | la orden fue entregada | escaneo el QR | el sistema presenta la orden como finalizada con su garantía |

#### US19 · Ver el historial de estados

`FT-44` · EP04 · **2 SP** · Sprint 3 · Jira: *US19 View status history*

**Como** cliente, **quiero** ver el historial de estados de mi orden, **para** saber qué ha pasado con mi equipo y cuándo.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden tiene cambios de estado | consulto el seguimiento | el sistema presenta cada estado con su fecha en orden cronológico |
| 2 | la orden solo fue recibida | consulto el seguimiento | el sistema presenta «Recibido» con su fecha como paso actual y los pasos siguientes atenuados y sin fecha |

#### US18 · Recibir avisos por correo

`FT-54` · EP04 · **3 SP** · Sprint 5 · Jira: *US18 Receive email notifications*

**Como** cliente, **quiero** recibir un correo cuando mi orden cambia de estado o hay un presupuesto por responder, **para** enterarme sin consultar.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden cambia de estado | el cambio se registra | recibo un correo con el nuevo estado, el nombre del taller y el acceso al seguimiento |
| 2 | el técnico envía un presupuesto | la orden pasa a «Esperando aprobación» | recibo un correo con el total, la vigencia y mi enlace de aprobación |
| 3 | el servicio de correo no está disponible | ocurre un cambio de estado | el cambio se registra igual y el aviso queda en la bandeja de salida para reintento |
| 4 | elijo «Dejar de recibir avisos por correo» en un mensaje | ocurre otro evento | el taller deja de enviarme avisos por correo; puedo seguir mi orden con el código |

#### US30 · Recibir avisos por WhatsApp

`FT-56` · EP04 · **5 SP** · Sprint 5 · Jira: *US30 Receive WhatsApp notifications*

**Como** cliente, **quiero** recibir los avisos importantes por WhatsApp, **para** enterarme en el canal que más uso.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | acepté recibir avisos por WhatsApp al registrarme | se crea mi orden (US06), recibo un presupuesto (US13), la orden pasa a «Listo para recoger» o «Por devolver», vence el plazo de recojo (US25) o cambia mi código (US33) | recibo del número de FixTrack un mensaje de plantilla aprobada con el nombre de mi taller, el estado y mi enlace |
| 2 | no acepté avisos por WhatsApp | ocurre un evento | el sistema solo envía correo y no usa mi número para WhatsApp |
| 3 | respondo «STOP» | ocurre otro evento | el sistema deja de enviarme mensajes por WhatsApp de cualquier taller, porque todos usan el mismo número de FixTrack, y lo registra |
| 4 | retiro mi aceptación en el taller | ocurre otro evento | el sistema deja de enviarme los mensajes por WhatsApp de ese taller y lo registra |

#### US25 · Avisar y controlar el plazo de recojo

`FT-66` · EP04 · **3 SP** · Sprint 6 · Jira: *US25 Pickup notices and deadline*

**Como** dueño, **quiero** que el sistema avise al cliente cuando su equipo está listo y controle el plazo de recojo, **para** no acumular equipos sin dueño.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden pasa a «Listo para recoger» o «Por devolver» | se registra el cambio | el cliente recibe un aviso con el plazo configurado por el taller (15 días por defecto) |
| 2 | el plazo vence sin recojo | corresponde el recordatorio | el sistema envía un segundo aviso y lo registra en el historial |
| 3 | pasaron 30 días desde el primer aviso y se enviaron al menos dos avisos | el dueño lo confirma | la orden pasa a «Abandonado»; el sistema no dispone del equipo |
| 4 | un mismo aviso se envía por correo y por WhatsApp | se cuentan los avisos | cuenta como uno si salió por al menos un canal, y no cuenta si falló en todos |
| 5 | el cliente no tiene correo ni WhatsApp, o sus avisos fallaron | el personal lo llama y registra la llamada | queda en el historial con fecha y responsable, y cuenta como un aviso |

### 3.4.5 EP05 · Shops & Access

#### US20 · Registrar el taller

`FT-20` · EP05 · **3 SP** · Sprint 1 · Jira: *US20 Sign up repair shop*

**Como** dueño de un taller, **quiero** registrar mi taller con una cuenta, **para** tener mi propio espacio en FixTrack.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el correo no está registrado | ingreso los datos del taller, una dirección pública libre (slug) y una contraseña válida | el sistema crea el taller como tenant nuevo y mi cuenta de dueño |
| 2 | el correo ya está registrado o el slug está en uso | intento registrarme | el sistema rechaza el registro e indica qué dato cambiar, sin revelar a quién pertenece |
| 3 | la contraseña tiene menos de 15 caracteres o aparece en listas de contraseñas filtradas | intento registrarme | el sistema rechaza el registro e indica el requisito |

#### US31 · Configurar el perfil y los plazos del taller

`FT-70` · EP05 · **3 SP** · Sprint 7 · Jira: *US31 Configure shop profile and defaults*

**Como** dueño, **quiero** configurar el logo, la dirección, el horario y los plazos por defecto de mi taller, **para** que mi página y mis órdenes reflejen cómo trabajo.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | soy dueño del taller | cambio la vigencia del presupuesto, los días de recojo o la garantía por defecto | las órdenes y presupuestos nuevos usan esos valores; los existentes no cambian |
| 2 | subo un logo | el archivo no es PNG, JPG o WebP o pesa más de 2 MB | el sistema lo rechaza e indica el motivo |
| 3 | soy técnico o recepcionista | intento cambiar la configuración | el sistema niega la operación |
| 4 | soy dueño del taller | desactivo los avisos por correo o por WhatsApp | mis clientes dejan de recibir avisos por ese canal; los correos de cuenta (verificación y contraseña) no cambian |

#### US32 · Ver la página pública del taller

`FT-72` · EP05 · **2 SP** · Sprint 7 · Jira: *US32 View public shop page*

**Como** visitante o cliente, **quiero** ver la página pública de un taller en fixtrack.pe/{slug}, **para** conocer su dirección, horario y garantía antes de llevar mi equipo.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el slug existe y el taller está activo | abro la página | el sistema presenta logo, nombre, dirección, horario, teléfono, WhatsApp, garantía por defecto y un acceso a «Sigue tu reparación» |
| 2 | el slug no existe o el taller está desactivado | abro la página | el sistema muestra una página de «taller no encontrado» sin datos internos |

#### US21 · Iniciar sesión

`FT-21` · EP05 · **3 SP** · Sprint 1 · Jira: *US21 Sign in*

**Como** usuario del taller, **quiero** iniciar sesión, **para** acceder a las funciones de mi rol en mi taller.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | las credenciales son correctas | inicio sesión | accedo a las funciones de mi rol solo dentro de mi taller |
| 2 | las credenciales son incorrectas | intento iniciar sesión | el sistema niega el acceso con un mensaje genérico que no revela qué dato es incorrecto |
| 3 | cierro sesión, pasan 30 minutos sin actividad o se cumplen 12 horas desde que ingresé | intento seguir trabajando | el sistema pide iniciar sesión otra vez |

#### US38 · Restablecer la contraseña

`FT-97` · EP05 · **2 SP** · Sprint 7 · Jira: *US38 Reset password*

**Como** usuario con cuenta (del taller o cliente), **quiero** restablecer mi contraseña si la olvidé, **para** volver a entrar sin pedir ayuda.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | ingreso mi correo en «¿Olvidaste tu contraseña?» | lo envío | el sistema muestra siempre el mismo mensaje, exista o no la cuenta, y si existe envía un enlace de un solo uso que vence en 30 minutos |
| 2 | abro un enlace vigente | defino una contraseña nueva que cumple NF03 | el sistema la guarda, invalida el enlace y cierra las demás sesiones abiertas |
| 3 | el enlace venció o ya se usó | lo abro | el sistema lo rechaza y ofrece pedir uno nuevo |
| 4 | la cuenta exige restablecer la contraseña por intentos fallidos (ES01) | la restablezco | puedo volver a iniciar sesión |

#### US41 · Cambiar mi contraseña

`FT-100` · EP05 · **2 SP** · Sprint 7 · Jira: *US41 Change password*

**Como** usuario con cuenta (del taller o cliente), **quiero** cambiar mi contraseña desde mi cuenta, **para** proteger mi acceso cuando sospecho que alguien la conoce.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | inicié sesión | escribo mi contraseña actual y una nueva que cumple NF03 | el sistema la cambia, cierra mis demás sesiones y me avisa por correo |
| 2 | la contraseña actual es incorrecta | intento cambiarla | el sistema lo rechaza y lo cuenta como intento fallido (ES01) |
| 3 | la contraseña nueva tiene menos de 15 caracteres o aparece en listas de contraseñas filtradas | intento guardarla | el sistema la rechaza e indica el requisito |

#### US22 · Gestionar cuentas del personal

`FT-68` · EP05 · **5 SP** · Sprint 6 · Jira: *US22 Manage staff accounts*

**Como** dueño, **quiero** invitar a mi personal con rol de recepcionista o técnico y desactivar sus cuentas, **para** que cada uno acceda solo a lo que le corresponde.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | soy dueño | invito a una persona por correo con rol de técnico | recibe un enlace de un solo uso que vence en 7 días; al abrirlo escribe su nombre y crea su contraseña, y su cuenta puede actualizar estados, diagnosticar y crear presupuestos, pero no gestionar personal |
| 2 | soy dueño | invito a una persona por correo con rol de recepcionista | sigue los mismos pasos y su cuenta puede registrar clientes, crear órdenes, registrar aprobaciones presenciales y entregas |
| 3 | desactivo una cuenta | ese usuario intenta usar el sistema | el sistema niega el acceso, revoca sus sesiones activas y deja sus órdenes «Sin asignar»; puedo reactivar la cuenta después |
| 4 | la invitación venció o la anulé | la persona abre el enlace | el sistema lo rechaza y le indica que pida una invitación nueva; puedo reenviarla |
| 5 | soy dueño | cambio el rol de una persona | el sistema cierra sus sesiones y, al volver a entrar, aplica los permisos del rol nuevo |

#### US37 · Consultar la auditoría de una orden

`FT-76` · EP05 · **2 SP** · Sprint 7 · Jira: *US37 View order audit trail*

**Como** dueño, **quiero** consultar la auditoría de una orden, **para** resolver un reclamo con pruebas.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | soy dueño y la orden es de mi taller | consulto su auditoría | el sistema presenta cada acción con autor, fecha, canal e IP en orden cronológico |
| 2 | soy técnico o recepcionista | intento consultar la auditoría | el sistema niega la operación |

#### US23 · Cambiar el idioma de la aplicación

`FT-92` · EP05 · **2 SP** · Sprint 9 · Jira: *US23 Switch app language*

**Como** usuario, **quiero** usar la aplicación en inglés o en español, **para** trabajar en el idioma que prefiero.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la aplicación se presenta en el idioma del navegador o, si no es inglés ni español, en español | selecciono el otro idioma | los textos y mensajes se presentan en el idioma elegido |
| 2 | elegí un idioma | vuelvo a ingresar | la aplicación conserva mi elección |

#### US40 · Cambiar entre modo claro y oscuro

`FT-99` · EP05 · **2 SP** · Sprint 9 · Jira: *US40 Switch between light and dark mode*

**Como** usuario, **quiero** usar la landing y la aplicación en modo claro u oscuro, **para** verlas con comodidad según la luz del lugar.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | no elegí ningún modo | abro la landing o la aplicación | se muestra en el modo que tiene mi celular o computadora |
| 2 | estoy en la landing o en la aplicación | elijo claro, oscuro o, en Configuración, «igual que mi equipo» | el modo cambia al instante, sin perder lo que estaba escribiendo |
| 3 | elegí un modo | vuelvo a ingresar en el mismo equipo | la landing y la aplicación conservan mi elección |

### 3.4.6 EP07 · Customer Portal

#### US34 · Crear una cuenta de cliente

`FT-80` · EP07 · **3 SP** · Sprint 8 · Jira: *US34 Customer sign up*

**Como** cliente, **quiero** crear una cuenta opcional con mi correo, **para** ver todas mis reparaciones sin guardar códigos.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | mi correo no tiene cuenta | me registro con correo y contraseña | el sistema crea la cuenta sin acceso a órdenes hasta que verifique el correo |
| 2 | recibo el correo de verificación | abro el enlace dentro de 24 horas | la cuenta queda verificada |
| 3 | nunca creo una cuenta | sigo mi reparación con el código | todo funciona igual: la cuenta es opcional |
| 4 | ya tengo una cuenta verificada | inicio sesión con mi correo y contraseña | entro a «Mis reparaciones», con los mismos límites de sesión y de intentos que el personal (US21, ES01) |

#### US35 · Ver mis reparaciones

`FT-81` · EP07 · **3 SP** · Sprint 8 · Jira: *US35 View my repairs*

**Como** cliente con cuenta verificada, **quiero** ver en «Mis reparaciones» mis órdenes de todos los talleres, **para** tener mis equipos y garantías en un solo lugar.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | dos talleres distintos me registraron con el mismo correo verificado | abro «Mis reparaciones» | veo ambas órdenes, cada una con su taller, estado y garantía |
| 2 | no tengo órdenes vinculadas | abro «Mis reparaciones» | el sistema me explica cómo vincular una orden con su código |

#### US36 · Vincular una orden a mi cuenta

`FT-82` · EP07 · **3 SP** · Sprint 8 · Jira: *US36 Link order to my account*

**Como** cliente con cuenta, **quiero** vincular una orden con su código, **para** verla en mi cuenta aunque el taller no tenga mi correo.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | ingreso un código válido | pido vincular la orden | el sistema envía un código de confirmación de 6 dígitos, que vence en 10 minutos, al correo o WhatsApp registrado en la orden y la vincula cuando lo ingreso |
| 2 | no tengo acceso al contacto registrado en la orden | pido vincularla | la orden no se vincula (ES10) |

## 3.5 User stories no funcionales

Describen *cómo debe comportarse* el sistema (seguridad, rendimiento, privacidad), no qué hace. Se escriben como user stories para que sean verificables y estimables; una vez construidas, pasan a formar parte de la Definition of Done de todas las demás.

**14 stories · 30 story points.**

### 3.5.1 EP08 · Platform & Quality

#### NF01 · Accesibilidad WCAG 2.2 AA

`FT-94` · EP08 · **3 SP** · Sprint 9 · Jira: *NF01 Accessibility WCAG 2.2 AA*

**Como** usuario con discapacidad visual o motora, **quiero** usar la landing y la aplicación con teclado y lector de pantalla, **para** hacer mis trámites sin ayuda.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | cualquier vista nueva | se ejecuta la auditoría automática (axe) en CI | no hay errores críticos ni graves y el contraste de texto es de al menos 4.5:1 |
| 2 | navego solo con teclado | recorro un flujo completo (crear orden, aprobar presupuesto) | todos los controles son alcanzables, tienen foco visible y nombre accesible |

#### NF02 · Rendimiento

`FT-95` · EP08 · **2 SP** · Sprint 9 · Jira: *NF02 Performance budget*

**Como** cliente en un celular con 4G, **quiero** que el seguimiento cargue rápido, **para** no abandonar la consulta.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la vista de seguimiento | se mide con Lighthouse en perfil móvil | el LCP es menor a 2.5 s y el puntaje de rendimiento es de al menos 85 |
| 2 | el API bajo carga normal de demo | se ejecuta la prueba de carga de 50 usuarios concurrentes | el percentil 95 de respuesta es menor a 500 ms |

#### NF03 · Transporte y credenciales seguras

`FT-25` · EP08 · **3 SP** · Sprint 1 · Jira: *NF03 Secure transport and credentials*

**Como** dueño de un taller, **quiero** que mis credenciales y datos viajen y se guarden protegidos, **para** no perder el control de mi taller.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | cualquier petición HTTP | llega al servidor | se redirige a HTTPS (TLS 1.2 o superior) y la respuesta incluye HSTS |
| 2 | se registra una contraseña | se guarda | se almacena con Argon2id (mínimo 19 MiB, 2 iteraciones, paralelismo 1), admite 15 a 64+ caracteres y no exige reglas de composición |

#### NF04 · Privacidad de datos personales

`FT-35` · EP08 · **2 SP** · Sprint 2 · Jira: *NF04 Personal data privacy*

**Como** cliente, **quiero** que mis datos se usen solo para mi reparación, **para** confiar en el taller.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | se registran mis datos | antes de guardarlos | se me informa finalidad, responsable, plazo de conservación y derechos (Ley 29733, art. 18) |
| 2 | cualquier formulario del sistema | se revisa | no existe ningún campo para claves, PIN o patrón de desbloqueo del equipo |

#### NF05 · Retención y anonimización

`FT-85` · EP08 · **2 SP** · Sprint 8 · Jira: *NF05 Data retention*

**Como** cliente, **quiero** que mis datos de contacto no se guarden para siempre, **para** reducir el riesgo si hay una filtración.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | pasaron 24 meses desde el fin de la garantía de su última orden o, si no tuvo garantía, desde su cierre | corre el trabajo diario de retención | nombre, correo y teléfono se borran del cliente, de la constancia de entrega y de los avisos enviados, y los datos técnicos de la orden se conservan |
| 2 | un cliente ejerce su derecho de cancelación | el dueño lo registra | sus datos de contacto se anonimizan en máximo 10 días hábiles y queda constancia |

#### NF06 · Respaldo y restauración

`FT-86` · EP08 · **2 SP** · Sprint 8 · Jira: *NF06 Backup and restore*

**Como** dueño, **quiero** que mis órdenes no se pierdan, **para** seguir trabajando ante una falla.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | cada día a las 03:00 | corre el respaldo | se genera una copia cifrada de la base de datos fuera del servidor principal (pérdida máxima: 24 h) |
| 2 | termina un sprint | se ejecuta la prueba de restauración | la copia se restaura en un entorno limpio y el resultado se documenta |

#### NF07 · Auditoría inmutable

`FT-75` · EP08 · **2 SP** · Sprint 7 · Jira: *NF07 Immutable audit log*

**Como** dueño, **quiero** que las acciones importantes queden registradas sin posibilidad de edición, **para** tener pruebas ante un reclamo en Indecopi.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | ocurre un cambio de estado, un presupuesto, una respuesta del cliente, un aviso enviado o fallido, una corrección de datos de contacto o un cambio de permisos | se confirma | se guarda autor (o token), fecha UTC, IP, canal y datos clave |
| 2 | cualquier usuario o proceso de la aplicación | intenta actualizar o borrar un registro de auditoría | la base de datos lo impide (permiso solo de inserción) |

#### NF08 · Gestión de incidentes

`FT-87` · EP08 · **1 SP** · Sprint 8 · Jira: *NF08 Incident response*

**Como** cliente, **quiero** que el taller y la plataforma reaccionen ante una filtración, **para** proteger mis derechos.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | ocurre un incidente que cumple las condiciones del reglamento | se detecta | se notifica a la ANPD en máximo 48 horas, a los titulares afectados y, si es digital, al CNSD |
| 2 | ocurre cualquier incidente, aunque no corresponda notificarlo | se detecta | se registra en la bitácora de incidentes y se revisa en la retrospectiva |

#### NF09 · Internacionalización

`FT-93` · EP08 · **1 SP** · Sprint 9 · Jira: *NF09 Internationalization*

**Como** usuario, **quiero** ver la plataforma, los avisos y los errores en mi idioma, **para** entender todo lo que pasa.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | cualquier texto visible | se revisa en CI | proviene de los archivos de traducción en inglés y español; no hay textos fijos en el código |
| 2 | el API responde un error | el cliente envía Accept-Language: es | el detalle del error viene en español |
| 3 | un cliente elige inglés en su seguimiento | se le envía un aviso | el correo o el WhatsApp sale en inglés; si no eligió idioma, sale en español |

#### NF10 · Aislamiento entre talleres

`FT-24` · EP08 · **3 SP** · Sprint 1 · Jira: *NF10 Tenant isolation*

**Como** dueño de un taller, **quiero** que ningún otro taller pueda ver ni cambiar mis datos, **para** confiar en una plataforma compartida.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | cualquier endpoint que lee o escribe datos de un taller | se ejecuta la batería de pruebas cruzadas en CI | ninguna petición con token del taller A obtiene o modifica datos del taller B |
| 2 | una consulta llega a PostgreSQL sin el identificador de taller en la sesión | se ejecuta | la política de seguridad por filas (RLS) no devuelve filas |

#### NF11 · Verificación ASVS 5.0 nivel 2

`FT-96` · EP08 · **3 SP** · Sprint 9 · Jira: *NF11 ASVS 5.0 level 2 verification*

**Como** dueño de un taller, **quiero** que la plataforma cumpla un estándar de seguridad reconocido, **para** confiarle los datos de mis clientes.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | cierra cada release | se revisa la lista de verificación ASVS 5.0 nivel 2 | cada requisito aplicable está marcado como cumplido, con evidencia, o como riesgo aceptado con motivo |
| 2 | se ejecuta el escaneo dinámico OWASP ZAP sobre el entorno de demo | termina | no hay hallazgos de riesgo alto abiertos |

#### NF12 · Observabilidad sin datos personales

`FT-79` · EP08 · **2 SP** · Sprint 7 · Jira: *NF12 Privacy-safe observability*

**Como** developer, **quiero** registrar lo que ocurre en el sistema sin exponer datos personales, **para** diagnosticar fallas y ataques.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | ocurre una petición | se registra | el log es estructurado (JSON), tiene un identificador de correlación y no contiene contraseñas, tokens, correos ni teléfonos completos |
| 2 | ocurren 10 fallos de autorización desde una misma IP en 5 minutos | se detecta | se genera una alerta |

#### NF13 · Calidad del código

`FT-19` · EP08 · **2 SP** · Sprint 0 · Jira: *NF13 Code quality gates*

**Como** developer, **quiero** que cada cambio pase controles automáticos de calidad, **para** mantener el código sano aunque lo genere con IA.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | abro un pull request | corre el pipeline | compilación, linters, pruebas y análisis estático pasan, y la cobertura de las capas de dominio y aplicación es de al menos 80 % |
| 2 | una dependencia tiene una vulnerabilidad crítica o alta conocida | corre el pipeline | el pull request no se puede fusionar |

#### NF14 · Seguridad del navegador

`FT-36` · EP08 · **2 SP** · Sprint 2 · Jira: *NF14 Browser security headers*

**Como** cliente, **quiero** que el sitio me proteja de scripts maliciosos, **para** usar FixTrack sin riesgo.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | cualquier respuesta de la landing, la app o el API | se inspeccionan las cabeceras | incluyen Content-Security-Policy restrictiva, X-Content-Type-Options, Referrer-Policy y frame-ancestors none |
| 2 | la app guarda la sesión | se revisa la cookie de refresh | es HttpOnly, Secure y SameSite=Strict; el token de acceso no se guarda en localStorage |

## 3.6 Technical stories

Describen trabajo técnico desde el rol developer: endpoints del API, infraestructura y calidad. Sus criterios cubren peticiones y respuestas concretas.

**20 stories · 59 story points.**

### 3.6.1 EP02 · Repair Order Management

#### TS01 · Endpoint para crear órdenes

`FT-31` · EP02 · **3 SP** · Sprint 2 · Jira: *TS01 Create repair order endpoint*

**Como** developer, **quiero** un endpoint para crear órdenes de reparación, **para** que la aplicación registre el ingreso de equipos.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el token es válido y los datos completos | se envía POST /api/v1/repair-orders | el API responde 201 con la orden en el taller del token y un código de 13 caracteres generado con un generador criptográficamente seguro |
| 2 | falta el identificador del equipo | se envía la petición | el API responde 400 con Problem Details |
| 3 | no hay token | se envía la petición | el API responde 401 |

#### TS02 · Endpoint para cambiar el estado

`FT-40` · EP02 · **3 SP** · Sprint 3 · Jira: *TS02 Update status endpoint*

**Como** developer, **quiero** un endpoint para cambiar el estado de una orden, **para** aplicar las reglas de transición en un solo lugar del dominio.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la transición es válida | se envía PATCH /api/v1/repair-orders/{id}/status | el API responde 200 con el nuevo estado y publica el evento de dominio |
| 2 | la transición no está permitida | se envía la petición | el API responde 409 con el motivo |
| 3 | la orden no existe en el taller del token | se envía la petición | el API responde 404 |

#### TS18 · Subida segura de fotos

`FT-32` · EP02 · **3 SP** · Sprint 2 · Jira: *TS18 Secure photo upload*

**Como** developer, **quiero** un servicio de subida de fotos de ingreso, documentos firmados, firmas y logos, **para** guardarlos sin riesgo para la plataforma.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | se sube una imagen PNG, JPG o WebP de hasta 5 MB, o de hasta 2 MB si es un logo | el API la recibe | valida los bytes de firma, la reprocesa para quitar metadatos (incluida la ubicación), la renombra con un identificador aleatorio y la guarda fuera del servidor web, por taller |
| 2 | el archivo no es una imagen válida, pesa más del límite o supera 8000 px por lado | se sube | el API responde 400 o 413 y no guarda nada |

### 3.6.2 EP03 · Quotes & Approvals

#### TS04 · Endpoints de presupuestos

`FT-48` · EP03 · **5 SP** · Sprint 4 · Jira: *TS04 Quote endpoints*

**Como** developer, **quiero** endpoints para crear presupuestos, nuevas versiones y registrar respuestas, **para** soportar todo el flujo de aprobación.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la orden tiene diagnóstico | se envía POST /api/v1/repair-orders/{id}/quotes con ítems válidos | el API responde 201 con el borrador, su total y su versión |
| 2 | el borrador está completo | se envía PATCH /api/v1/quotes/{id}/status con «Pending» | el API responde 200 con la vigencia, y la orden pasa a «Esperando aprobación» en la misma transacción |
| 3 | el token de aprobación es válido | se envía POST /api/v1/quote-responses con la decisión | el API responde 200 y actualiza el presupuesto y la orden en una sola transacción |
| 4 | el presupuesto está vencido, reemplazado o ya respondido | el personal registra una respuesta presencial | el API responde 409 con el motivo |

#### TS08 · Enlaces de aprobación de un solo uso

`FT-49` · EP03 · **3 SP** · Sprint 4 · Jira: *TS08 Single-use approval links*

**Como** developer, **quiero** enlaces de aprobación ligados a un presupuesto, **para** que solo el destinatario pueda responderlo.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | se envía un presupuesto | se genera un enlace por cada canal del cliente | usa un token aleatorio de 128 bits, se guarda solo su hash, se liga a la versión y vence con el presupuesto |
| 2 | el token ya se usó, venció o fue anulado | se intenta responder con él | el API responde 410; abrir el enlace solo muestra el presupuesto en lectura |
| 3 | se emite una versión nueva o se reenvía el enlace | se genera el nuevo | los anteriores dejan de ser válidos |

### 3.6.3 EP04 · Tracking & Notifications

#### TS03 · Endpoint público de seguimiento

`FT-42` · EP04 · **2 SP** · Sprint 3 · Jira: *TS03 Public tracking endpoint*

**Como** developer, **quiero** un endpoint público de seguimiento, **para** que el cliente consulte su orden sin autenticarse.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el código existe y está vigente | se envía GET /api/v1/tracking/{code} | el API responde 200 con taller, estado, equipo, historial, total y garantía, sin datos de contacto |
| 2 | el código no existe o venció | se envía la petición | el API responde 404 con el mismo tiempo de respuesta que un código válido |
| 3 | una IP supera 20 consultas por minuto | envía otra | el API responde 429 |

#### TS07 · Bandeja de salida y correo

`FT-55` · EP04 · **3 SP** · Sprint 5 · Jira: *TS07 Outbox and email service*

**Como** developer, **quiero** una bandeja de salida transaccional para avisos y la integración con el proveedor de correo, **para** no perder avisos ni bloquear los cambios de estado.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | ocurre un evento que requiere aviso | se confirma la transacción | el aviso se guarda en la tabla outbox y un proceso en segundo plano lo envía |
| 2 | el proveedor responde con error | se procesa el aviso | se reintenta con espera exponencial hasta 5 veces y luego queda como fallido para revisión |

#### TS12 · Integración con WhatsApp Cloud API

`FT-57` · EP04 · **5 SP** · Sprint 5 · Jira: *TS12 WhatsApp Cloud API integration*

**Como** developer, **quiero** enviar por WhatsApp Cloud API los avisos con plantillas de utilidad y el código de confirmación con una plantilla de autenticación (US36), **para** llegar al cliente por su canal principal.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | hay un aviso por WhatsApp en la outbox y el cliente aceptó ese canal | se procesa | se envía la plantilla aprobada correspondiente con el número en formato E.164 y se guarda el id del mensaje |
| 2 | Meta envía un estado de entrega o un «STOP» al webhook | llega la petición | se verifica la firma X-Hub-Signature-256 antes de procesarla; si no es válida se descarta |

#### TS19 · Trabajos programados

`FT-61` · EP04 · **2 SP** · Sprint 5 · Jira: *TS19 Scheduled jobs*

**Como** developer, **quiero** trabajos programados idempotentes, **para** vencer presupuestos, enviar recordatorios de recojo y anonimizar datos a tiempo.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | es la hora programada | corre el trabajo de vencimientos | los presupuestos con vigencia pasada pasan a «Vencido» y se avisa al técnico; si era un adicional, la orden vuelve a «En reparación» |
| 2 | el trabajo se ejecuta dos veces por error | termina | no se duplican avisos ni cambios |

### 3.6.4 EP05 · Shops & Access

#### TS05 · Endpoints de autenticación

`FT-22` · EP05 · **3 SP** · Sprint 1 · Jira: *TS05 Authentication endpoints*

**Como** developer, **quiero** endpoints de registro, inicio y cierre de sesión, **para** emitir tokens con el rol y el taller del usuario.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | los datos de registro son válidos | se envía POST /api/v1/authentication/sign-up | el API responde 201 y guarda la contraseña con Argon2id |
| 2 | las credenciales son correctas | se envía POST /api/v1/authentication/sign-in | el API responde 200 con un JWT de 15 minutos que incluye user_id, rol, shop_id y el id de la sesión, y un refresh token rotativo en cookie HttpOnly |
| 3 | la cuenta está en espera por intentos fallidos | llega un nuevo intento | el API responde 429 con el tiempo de espera |
| 4 | la sesión se cerró, fue revocada o llegó a su límite (30 minutos sin uso o 12 horas) | se usa su token | el API responde 401 |
| 5 | el usuario envía su contraseña actual y una nueva válida (US41) | se envía PUT /api/v1/users/me/password | el API responde 204 y revoca las demás sesiones |

#### TS10 · Aislamiento por taller

`FT-23` · EP05 · **5 SP** · Sprint 1 · Jira: *TS10 Tenant isolation layer*

**Como** developer, **quiero** que el taller de cada petición se tome solo del token y se aplique a todas las consultas, **para** que ningún desarrollador (ni la IA) pueda olvidar el filtro.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | llega una petición autenticada | el middleware la procesa | el shop_id se toma del JWT validado, se fija en un contexto de solo lectura y se envía a PostgreSQL como variable de sesión para RLS |
| 2 | una entidad pertenece a un taller | EF Core arma la consulta | el filtro global por shop_id se aplica siempre; desactivarlo exige un permiso explícito y queda en el log |
| 3 | el cliente envía un shop_id en la URL o el cuerpo | se procesa | se usa solo como selector y se valida contra el taller del token |

#### TS11 · Resolver el taller por su slug

`FT-71` · EP05 · **2 SP** · Sprint 7 · Jira: *TS11 Resolve shop by slug*

**Como** developer, **quiero** un endpoint público que devuelva el perfil de un taller por su slug, **para** construir la página pública.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el slug existe | se envía GET /api/v1/shops/{slug} | el API responde 200 solo con datos públicos (nombre, logo, dirección, horario, teléfonos y garantía) |
| 2 | el slug no existe | se envía la petición | el API responde 404 |

### 3.6.5 EP06 · Security

#### TS09 · Registro de auditoría

`FT-74` · EP06 · **2 SP** · Sprint 7 · Jira: *TS09 Audit log*

**Como** developer, **quiero** registrar cada acción relevante en un log de auditoría, **para** reconstruir quién hizo qué y cuándo.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | ocurre una de las acciones de NF07 | se confirma | se registra tipo de acción, autor o token, taller, fecha, IP y datos clave |
| 2 | existe un registro | alguien intenta editarlo o eliminarlo | el API y la base de datos lo impiden |

### 3.6.6 EP07 · Customer Portal

#### TS20 · Endpoints de cuenta de cliente

`FT-83` · EP07 · **3 SP** · Sprint 8 · Jira: *TS20 Customer account endpoints*

**Como** developer, **quiero** endpoints de registro, verificación y órdenes del cliente, **para** construir el portal del cliente separado del personal.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el cliente se registra | se envía POST /api/v1/customer-accounts | el API responde 201 y envía el enlace de verificación de un solo uso (24 h) |
| 2 | el cliente está verificado | se envía GET /api/v1/customer-accounts/me/repairs | el API devuelve solo órdenes vinculadas a su cuenta, de cualquier taller |
| 3 | un token de personal del taller | llama a un endpoint de cliente | el API responde 403 |
| 4 | el cliente tiene una cuenta | se envía POST /api/v1/authentication/sign-in con el tipo de cuenta «Customer» | el API responde 200 con un JWT sin shop_id, que solo sirve en los endpoints de cliente |

### 3.6.7 EP08 · Platform & Quality

#### TS13 · Esqueleto de la solución por capas

`FT-13` · EP08 · **3 SP** · Sprint 0 · Jira: *TS13 Layered solution skeleton*

**Como** developer, **quiero** el esqueleto del API y del frontend con un bounded context de ejemplo de punta a punta, **para** que todo el código nuevo siga la misma arquitectura.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | la solución está creada | se ejecuta GET /api/v1/health | el API responde 200 desde la capa Interfaces pasando por Application |
| 2 | el frontend está creado | abre la ruta inicial | la vista consume el API a través de su capa de infraestructura y muestra el estado |

#### TS14 · Pipeline de integración continua

`FT-14` · EP08 · **3 SP** · Sprint 0 · Jira: *TS14 CI pipeline*

**Como** developer, **quiero** un pipeline que compile, pruebe y analice cada push y pull request, **para** detectar errores y vulnerabilidades antes de fusionar.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | hago push a una rama | corre GitHub Actions | se ejecutan compilación, pruebas, cobertura, CodeQL, revisión de dependencias y búsqueda de secretos |
| 2 | alguna etapa falla | intento fusionar a develop | la protección de rama lo impide |

#### TS15 · Migraciones y datos semilla

`FT-15` · EP08 · **2 SP** · Sprint 0 · Jira: *TS15 Database migrations and seed*

**Como** developer, **quiero** que el esquema de la base de datos se cree con migraciones versionadas, **para** reproducir cualquier entorno igual.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | una base de datos vacía | se aplican las migraciones | se crean tablas, índices, políticas RLS y permisos de solo inserción en auditoría |
| 2 | el entorno es de desarrollo | se ejecuta la semilla | se crean dos talleres de prueba con personal y órdenes ficticias |

#### TS16 · Errores uniformes y logging

`FT-16` · EP08 · **2 SP** · Sprint 0 · Jira: *TS16 Problem details and logging*

**Como** developer, **quiero** que todos los errores del API sigan RFC 9457 (Problem Details) y que los logs sean estructurados, **para** que el frontend los trate igual y no se filtren detalles internos.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | ocurre un error de validación | el API responde | devuelve 400 con application/problem+json, un código de error estable y los campos inválidos |
| 2 | ocurre una excepción no controlada | el API responde | devuelve 500 genérico sin stack trace, y el log guarda el detalle con el identificador de correlación |

#### TS17 · Despliegue continuo

`FT-17` · EP08 · **3 SP** · Sprint 0 · Jira: *TS17 Continuous deployment*

**Como** developer, **quiero** que cada fusión despliegue la landing y la app en Azure Static Web Apps y el API en Azure App Service, **para** mostrar cada incremento al final del sprint.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | se fusiona un release a main | termina el pipeline | las migraciones se aplican y las tres piezas quedan desplegadas con la etiqueta de versión v0.x.0 |
| 2 | el despliegue falla la verificación de salud | termina | se mantiene la versión anterior y se notifica el fallo |

#### TS06 · Documentación OpenAPI

`FT-18` · EP08 · **2 SP** · Sprint 0 · Jira: *TS06 OpenAPI documentation*

**Como** developer, **quiero** que todos los endpoints estén documentados con OpenAPI, **para** probar e integrar el API sin leer el código.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el API está desplegado en desarrollo | se accede a la documentación | se listan todos los endpoints con parámetros, respuestas y ejemplos |
| 2 | el entorno es de producción | se intenta abrir la documentación interactiva | no está expuesta públicamente |

## 3.7 Evil stories

Una *evil user story* describe lo que un atacante o un usuario malintencionado quiere lograr. Se redacta como una user story, pero sus escenarios describen **cómo el sistema lo impide**. Así los riesgos de seguridad se vuelven trabajo estimable dentro del backlog.

**13 stories · 31 story points.**

### 3.7.1 EP06 · Security

#### ES01 · Fuerza bruta en el inicio de sesión

`FT-78` · EP06 · **3 SP** · Sprint 7 · Jira: *ES01 Brute-force sign-in*

**Como** atacante, **quiero** probar muchas contraseñas sobre una cuenta, **para** tomar el control de un taller.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | una cuenta acumula 5 intentos fallidos | llega otro intento | el sistema aplica espera progresiva (1, 2, 4… hasta 60 s) sin bloquear la cuenta |
| 2 | una IP genera intentos fallidos sobre varias cuentas | supera el límite por IP | el sistema la restringe temporalmente |
| 3 | una cuenta llega a 100 intentos fallidos | ocurre el siguiente | el sistema exige restablecer la contraseña y avisa al dueño |

#### ES02 · Adivinar códigos de seguimiento

`FT-45` · EP06 · **3 SP** · Sprint 3 · Jira: *ES02 Tracking code enumeration*

**Como** atacante, **quiero** probar códigos de seguimiento al azar, **para** ver órdenes de otros clientes.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el código tiene 13 caracteres Crockford Base32 aleatorios (65 bits) | el atacante prueba códigos | la probabilidad de acertar es despreciable |
| 2 | una IP supera 20 consultas por minuto | envía otra | el sistema la restringe |
| 3 | el taller regenera un código (US33) | se usa el anterior | el sistema no encuentra la orden |

#### ES03 · Responder un presupuesto ajeno

`FT-52` · EP06 · **3 SP** · Sprint 4 · Jira: *ES03 Answer another customer's quote*

**Como** usuario malintencionado, **quiero** aprobar o rechazar un presupuesto que no es mío, **para** perjudicar a otro cliente o al taller.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | solo conozco el código de seguimiento | intento responder el presupuesto | el sistema lo impide porque la respuesta exige el enlace enviado al contacto del cliente |
| 2 | el token es de otra versión o ya se usó | lo uso | el sistema rechaza la operación |

#### ES04 · Escalar privilegios entre roles

`FT-69` · EP06 · **2 SP** · Sprint 6 · Jira: *ES04 Role privilege escalation*

**Como** recepcionista malintencionado, **quiero** ejecutar acciones del técnico o del dueño, **para** alterar presupuestos, personal o configuración.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | tengo rol de recepcionista | intento crear un presupuesto | el API responde 403 |
| 2 | no soy dueño | intento crear cuentas, cambiar configuración o ver auditoría | el API responde 403 |

#### ES05 · Inyectar código en los campos

`FT-33` · EP06 · **2 SP** · Sprint 2 · Jira: *ES05 Injection through input fields*

**Como** atacante, **quiero** enviar código malicioso en campos de texto, **para** leer la base de datos o ejecutar scripts en el navegador de otros.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | un campo recibe una sentencia SQL | se procesa | se trata como dato (consultas parametrizadas) y la consulta no se altera |
| 2 | un campo recibe un script | otro usuario ve ese dato | se presenta como texto escapado y la CSP impide su ejecución |

#### ES06 · Usar tokens falsos o vencidos

`FT-26` · EP06 · **2 SP** · Sprint 1 · Jira: *ES06 Forged or expired token*

**Como** atacante, **quiero** usar un token manipulado, vencido o con algoritmo «none», **para** acceder al API sin iniciar sesión.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el token tiene firma inválida o algoritmo no permitido | se usa | el API responde 401 |
| 2 | el token venció o su refresh fue revocado | se usa | el API responde 401 |

#### ES07 · Alterar un presupuesto aprobado

`FT-53` · EP06 · **3 SP** · Sprint 4 · Jira: *ES07 Tamper with approved quote*

**Como** técnico malintencionado, **quiero** modificar el monto de un presupuesto ya aprobado, **para** cobrar más de lo acordado.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | el presupuesto fue aprobado | se intenta modificar ítems o total | el dominio rechaza la operación |
| 2 | se necesita un costo extra | el técnico lo intenta | solo puede crear un presupuesto adicional que el cliente debe aprobar |

#### ES08 · Negar una aprobación

`FT-77` · EP06 · **2 SP** · Sprint 7 · Jira: *ES08 Repudiate an approval*

**Como** cliente de mala fe, **quiero** negar que aprobé un presupuesto, **para** no pagar la reparación.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | aprobé un presupuesto | surge un reclamo | el dueño consulta la auditoría con canal, fecha, IP o firma, versión, total y repuestos aceptados |
| 2 | existe ese registro | alguien intenta modificarlo | el sistema lo impide |

#### ES09 · Ver datos de otro taller

`FT-27` · EP06 · **3 SP** · Sprint 1 · Jira: *ES09 Cross-tenant access (BOLA)*

**Como** empleado de un taller, **quiero** cambiar el id en la URL o en el cuerpo de una petición, **para** ver o modificar órdenes, clientes o personal de otro taller.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | tengo un token del taller A | pido GET /repair-orders/{id} de una orden del taller B | el API responde 404 y registra el intento |
| 2 | envío un shop_id del taller B en el cuerpo | creo o modifico un recurso | el API ignora ese valor, usa el taller del token o responde 403 si no coinciden |

#### ES10 · Vincular una orden ajena

`FT-84` · EP06 · **2 SP** · Sprint 8 · Jira: *ES10 Link someone else's order*

**Como** usuario malintencionado, **quiero** vincular a mi cuenta una orden con un código que vi o robé, **para** espiar las reparaciones de otra persona.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | conozco el código pero no el contacto registrado | pido vincular la orden | el sistema envía la confirmación solo al contacto de la orden y no vincula nada sin ese código |
| 2 | fallo 5 veces el código de confirmación | sigo intentando | el sistema bloquea la vinculación de esa orden por 1 hora y avisa al contacto |

#### ES11 · Abusar de los avisos

`FT-60` · EP06 · **2 SP** · Sprint 5 · Jira: *ES11 Notification abuse*

**Como** atacante, **quiero** disparar reenvíos masivos de enlaces o mensajes, **para** molestar a un cliente o generar costos de WhatsApp al taller.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | una orden recibe 3 reenvíos en una hora | se pide otro | el sistema lo rechaza con 429 |
| 2 | una IP pide reenvíos sobre muchas órdenes | supera el límite | el sistema la restringe y registra una alerta |

#### ES12 · Subir archivos maliciosos

`FT-34` · EP06 · **2 SP** · Sprint 2 · Jira: *ES12 Malicious file upload*

**Como** atacante, **quiero** subir un archivo ejecutable o una imagen manipulada como foto de ingreso o logo, **para** ejecutar código o atacar a otros usuarios.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | subo un archivo con extensión .jpg pero contenido HTML o ejecutable | se valida | el sistema lo rechaza por su firma de bytes |
| 2 | subo una imagen con metadatos o scripts embebidos | se procesa | el sistema la reprocesa, elimina metadatos y la sirve con su Content-Type real desde un dominio sin cookies |

#### ES13 · Falsificar el webhook de WhatsApp

`FT-58` · EP06 · **2 SP** · Sprint 5 · Jira: *ES13 Forged WhatsApp webhook*

**Como** atacante, **quiero** enviar peticiones falsas al webhook de WhatsApp, **para** marcar mensajes como entregados o dar de baja a clientes.

| # | Dado que | Cuando | Entonces |
|---|---|---|---|
| 1 | llega una petición sin firma o con firma inválida | se procesa | el sistema la descarta y responde 401 |
| 2 | llega una petición con firma válida repetida | se procesa | el sistema la ignora por idempotencia (id de evento ya visto) |

## 3.8 Product backlog

El *product backlog* es la lista ordenada de todo el trabajo del producto. Está ordenado por sprint: primero la base técnica y el núcleo del negocio (talleres, órdenes, seguimiento y presupuestos) y al final la landing. Las 8 épicas están en Jira como FT-5 a FT-12.

| # | Clave | ID | Story | Épica | SP | Sprint |
|---|---|---|---|---|---|---|
| 1 | FT-13 | TS13 | Esqueleto de la solución por capas | EP08 | 3 | S0 |
| 2 | FT-14 | TS14 | Pipeline de integración continua | EP08 | 3 | S0 |
| 3 | FT-15 | TS15 | Migraciones y datos semilla | EP08 | 2 | S0 |
| 4 | FT-16 | TS16 | Errores uniformes y logging | EP08 | 2 | S0 |
| 5 | FT-17 | TS17 | Despliegue continuo | EP08 | 3 | S0 |
| 6 | FT-18 | TS06 | Documentación OpenAPI | EP08 | 2 | S0 |
| 7 | FT-19 | NF13 | Calidad del código | EP08 | 2 | S0 |
| 8 | FT-20 | US20 | Registrar el taller | EP05 | 3 | S1 |
| 9 | FT-21 | US21 | Iniciar sesión | EP05 | 3 | S1 |
| 10 | FT-22 | TS05 | Endpoints de autenticación | EP05 | 3 | S1 |
| 11 | FT-23 | TS10 | Aislamiento por taller | EP05 | 5 | S1 |
| 12 | FT-24 | NF10 | Aislamiento entre talleres | EP08 | 3 | S1 |
| 13 | FT-25 | NF03 | Transporte y credenciales seguras | EP08 | 3 | S1 |
| 14 | FT-26 | ES06 | Usar tokens falsos o vencidos | EP06 | 2 | S1 |
| 15 | FT-27 | ES09 | Ver datos de otro taller | EP06 | 3 | S1 |
| 16 | FT-28 | US05 | Registrar cliente y equipo | EP02 | 3 | S2 |
| 17 | FT-29 | US06 | Crear orden de reparación | EP02 | 5 | S2 |
| 18 | FT-30 | US24 | Registrar el estado de ingreso del equipo | EP02 | 3 | S2 |
| 19 | FT-31 | TS01 | Endpoint para crear órdenes | EP02 | 3 | S2 |
| 20 | FT-32 | TS18 | Subida segura de fotos | EP02 | 3 | S2 |
| 21 | FT-33 | ES05 | Inyectar código en los campos | EP06 | 2 | S2 |
| 22 | FT-34 | ES12 | Subir archivos maliciosos | EP06 | 2 | S2 |
| 23 | FT-35 | NF04 | Privacidad de datos personales | EP08 | 2 | S2 |
| 24 | FT-36 | NF14 | Seguridad del navegador | EP08 | 2 | S2 |
| 25 | FT-37 | US07 | Listar órdenes del taller | EP02 | 3 | S3 |
| 26 | FT-38 | US08 | Ver el detalle de una orden | EP02 | 2 | S3 |
| 27 | FT-39 | US09 | Actualizar el estado de una orden | EP02 | 5 | S3 |
| 28 | FT-40 | TS02 | Endpoint para cambiar el estado | EP02 | 3 | S3 |
| 29 | FT-41 | US16 | Consultar el estado con el código | EP04 | 3 | S3 |
| 30 | FT-42 | TS03 | Endpoint público de seguimiento | EP04 | 2 | S3 |
| 31 | FT-43 | US17 | Acceder al seguimiento con QR | EP04 | 2 | S3 |
| 32 | FT-44 | US19 | Ver el historial de estados | EP04 | 2 | S3 |
| 33 | FT-45 | ES02 | Adivinar códigos de seguimiento | EP06 | 3 | S3 |
| 34 | FT-46 | US12 | Registrar el diagnóstico | EP03 | 2 | S4 |
| 35 | FT-47 | US13 | Crear presupuesto | EP03 | 5 | S4 |
| 36 | FT-48 | TS04 | Endpoints de presupuestos | EP03 | 5 | S4 |
| 37 | FT-49 | TS08 | Enlaces de aprobación de un solo uso | EP03 | 3 | S4 |
| 38 | FT-50 | US14 | Aprobar presupuesto | EP03 | 3 | S4 |
| 39 | FT-51 | US15 | Rechazar presupuesto | EP03 | 3 | S4 |
| 40 | FT-52 | ES03 | Responder un presupuesto ajeno | EP06 | 3 | S4 |
| 41 | FT-53 | ES07 | Alterar un presupuesto aprobado | EP06 | 3 | S4 |
| 42 | FT-54 | US18 | Recibir avisos por correo | EP04 | 3 | S5 |
| 43 | FT-55 | TS07 | Bandeja de salida y correo | EP04 | 3 | S5 |
| 44 | FT-56 | US30 | Recibir avisos por WhatsApp | EP04 | 5 | S5 |
| 45 | FT-57 | TS12 | Integración con WhatsApp Cloud API | EP04 | 5 | S5 |
| 46 | FT-58 | ES13 | Falsificar el webhook de WhatsApp | EP06 | 2 | S5 |
| 47 | FT-59 | US27 | Reenviar el enlace de aprobación | EP03 | 2 | S5 |
| 48 | FT-60 | ES11 | Abusar de los avisos | EP06 | 2 | S5 |
| 49 | FT-61 | TS19 | Trabajos programados | EP04 | 2 | S5 |
| 50 | FT-62 | US28 | Registrar una aprobación presencial | EP03 | 3 | S6 |
| 51 | FT-63 | US29 | Emitir una nueva versión de un presupuesto vencido | EP03 | 2 | S6 |
| 52 | FT-64 | US26 | Crear presupuesto adicional | EP03 | 3 | S6 |
| 53 | FT-65 | US11 | Registrar la entrega del equipo | EP02 | 3 | S6 |
| 54 | FT-66 | US25 | Avisar y controlar el plazo de recojo | EP04 | 3 | S6 |
| 55 | FT-67 | US10 | Asignar técnico a una orden | EP02 | 2 | S6 |
| 56 | FT-68 | US22 | Gestionar cuentas del personal | EP05 | 5 | S6 |
| 57 | FT-69 | ES04 | Escalar privilegios entre roles | EP06 | 2 | S6 |
| 58 | FT-70 | US31 | Configurar el perfil y los plazos del taller | EP05 | 3 | S7 |
| 59 | FT-71 | TS11 | Resolver el taller por su slug | EP05 | 2 | S7 |
| 60 | FT-72 | US32 | Ver la página pública del taller | EP05 | 2 | S7 |
| 61 | FT-73 | US33 | Regenerar el código de seguimiento | EP02 | 2 | S7 |
| 62 | FT-74 | TS09 | Registro de auditoría | EP06 | 2 | S7 |
| 63 | FT-75 | NF07 | Auditoría inmutable | EP08 | 2 | S7 |
| 64 | FT-76 | US37 | Consultar la auditoría de una orden | EP05 | 2 | S7 |
| 65 | FT-77 | ES08 | Negar una aprobación | EP06 | 2 | S7 |
| 66 | FT-78 | ES01 | Fuerza bruta en el inicio de sesión | EP06 | 3 | S7 |
| 67 | FT-79 | NF12 | Observabilidad sin datos personales | EP08 | 2 | S7 |
| 68 | FT-97 | US38 | Restablecer la contraseña | EP05 | 2 | S7 |
| 69 | FT-100 | US41 | Cambiar mi contraseña | EP05 | 2 | S7 |
| 70 | FT-80 | US34 | Crear una cuenta de cliente | EP07 | 3 | S8 |
| 71 | FT-81 | US35 | Ver mis reparaciones | EP07 | 3 | S8 |
| 72 | FT-82 | US36 | Vincular una orden a mi cuenta | EP07 | 3 | S8 |
| 73 | FT-83 | TS20 | Endpoints de cuenta de cliente | EP07 | 3 | S8 |
| 74 | FT-84 | ES10 | Vincular una orden ajena | EP06 | 2 | S8 |
| 75 | FT-85 | NF05 | Retención y anonimización | EP08 | 2 | S8 |
| 76 | FT-86 | NF06 | Respaldo y restauración | EP08 | 2 | S8 |
| 77 | FT-87 | NF08 | Gestión de incidentes | EP08 | 1 | S8 |
| 78 | FT-98 | US39 | Registrar un reingreso por garantía | EP02 | 3 | S8 |
| 79 | FT-88 | US01 | Conocer la propuesta de valor | EP01 | 2 | S9 |
| 80 | FT-89 | US02 | Conocer los beneficios por segmento | EP01 | 2 | S9 |
| 81 | FT-90 | US03 | Acceder a la aplicación desde la landing | EP01 | 2 | S9 |
| 82 | FT-91 | US04 | Cambiar el idioma de la landing | EP01 | 1 | S9 |
| 83 | FT-92 | US23 | Cambiar el idioma de la aplicación | EP05 | 2 | S9 |
| 84 | FT-99 | US40 | Cambiar entre modo claro y oscuro | EP05 | 2 | S9 |
| 85 | FT-93 | NF09 | Internacionalización | EP08 | 1 | S9 |
| 86 | FT-94 | NF01 | Accesibilidad WCAG 2.2 AA | EP08 | 3 | S9 |
| 87 | FT-95 | NF02 | Rendimiento | EP08 | 2 | S9 |
| 88 | FT-96 | NF11 | Verificación ASVS 5.0 nivel 2 | EP08 | 3 | S9 |
| | | | **Total** | | **234** | |

| Sprint | Objetivo (sprint goal) | Stories | SP |
|---|---|---|---|
| Sprint 0 · Preparación | Dejar listo el entorno, la arquitectura y el pipeline: un «hola mundo» de punta a punta desplegado y verificado. | 7 | 17 |
| Sprint 1 · Talleres y acceso | Un dueño puede registrar su taller e iniciar sesión, y ningún taller puede ver datos de otro. | 8 | 25 |
| Sprint 2 · Ingreso del equipo | El recepcionista registra cliente, equipo, fotos de ingreso y crea la orden con su código y QR. | 9 | 25 |
| Sprint 3 · Órdenes y seguimiento | El técnico avanza la orden por sus estados y el cliente la sigue con su código o QR. **Release v0.1.0 · MVP: órdenes y seguimiento.** | 9 | 25 |
| Sprint 4 · Presupuestos | El técnico envía un presupuesto con tipo de repuesto y el cliente lo aprueba o rechaza con un toque. | 8 | 27 |
| Sprint 5 · Avisos | El cliente recibe avisos por correo y WhatsApp sin que se pierda ninguno. **Release v0.2.0 · Presupuestos y avisos.** | 8 | 24 |
| Sprint 6 · Cierre de la orden y personal | El taller cierra cada orden con constancia (entrega, devolución, abandono) y gestiona a su personal. | 8 | 23 |
| Sprint 7 · Taller público y auditoría | Cada taller tiene su página pública, el dueño puede probar cualquier acción ante un reclamo y cualquier usuario puede restablecer o cambiar su contraseña. **Release v0.3.0 · Plataforma multi-taller.** | 12 | 26 |
| Sprint 8 · Portal del cliente | El cliente ve en una sola cuenta sus reparaciones de todos los talleres y el taller atiende los reingresos por garantía. | 9 | 22 |
| Sprint 9 · Landing y release | La landing presenta el producto, todo funciona en dos idiomas y en modo claro y oscuro, y la versión pasa la verificación ASVS nivel 2. **Release v1.0.0 · Producto completo.** | 10 | 20 |

### 3.8.1 Backlog en Jira

El backlog está cargado en el proyecto FixTrack de Jira (`fixtrack.atlassian.net`, clave FT) con las mismas claves, story points, épicas y etiquetas (`landing`, `frontend`, `api`, `technical`, `security`, `nfr`).

Las Figuras 11 a 15 muestran el backlog en Jira, de FT-13 a FT-96, sin repetir ninguna story. Se capturaron antes de agregar US38 (FT-97), US39 (FT-98), US40 (FT-99) y US41 (FT-100), que se sumaron al diseñar las pantallas del capítulo 4 y el modelo del capítulo 5; por eso el encabezado de la Figura 11 indica 84 actividades y 225 story points, y no las 88 y 234 de la sección 3.8. Todas están en «Por hacer» porque aún no empieza ningún sprint.

![Backlog de FixTrack en Jira, stories FT-13 a FT-26, con el encabezado con 84 actividades y 225 story points](../assets/images/fig-11-jira-backlog-1.png)

*Figura 11. Product backlog en Jira (1 de 5): FT-13 a FT-26.*

![Backlog de FixTrack en Jira, stories FT-27 a FT-42](../assets/images/fig-12-jira-backlog-2.png)

*Figura 12. Product backlog en Jira (2 de 5): FT-27 a FT-42.*

![Backlog de FixTrack en Jira, stories FT-43 a FT-59](../assets/images/fig-13-jira-backlog-3.png)

*Figura 13. Product backlog en Jira (3 de 5): FT-43 a FT-59.*

![Backlog de FixTrack en Jira, stories FT-60 a FT-75](../assets/images/fig-14-jira-backlog-4.png)

*Figura 14. Product backlog en Jira (4 de 5): FT-60 a FT-75.*

![Backlog de FixTrack en Jira, stories FT-76 a FT-96](../assets/images/fig-15-jira-backlog-5.png)

*Figura 15. Product backlog en Jira (5 de 5): FT-76 a FT-96.*
