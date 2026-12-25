# Capítulo 5. Software Design

Este capítulo convierte los requisitos del capítulo 3 y las pantallas del capítulo 4 en la estructura que se va a programar: en qué partes se divide el sistema, cómo se comunican, qué clases y tablas tiene y qué reglas protege cada una. Los nombres en inglés son los mismos que tendrán el código, el API y la base de datos (sección 3.2).

El diseño se hizo con asistencia de IA, que propuso los modelos y los comprobó contra el informe; el autor decidió y aprobó cada cambio (sección 1.4.5).

## 5.1 Bounded contexts

FixTrack se diseña con *Domain-Driven Design* (DDD, diseño guiado por el dominio): el código se organiza según el negocio y no según la tecnología. Un **bounded context** (contexto delimitado) es una parte del sistema con su propio modelo y su propio vocabulario, separada de las demás por un límite explícito. Sirve para que un cambio en los presupuestos, por ejemplo, no obligue a tocar el inicio de sesión.

### 5.1.1 Event storming

El *event storming* es una técnica de Alberto Brandolini (S65) para descubrir cómo funciona un negocio a partir de sus **eventos de dominio**: los hechos que ya ocurrieron y que le importan a alguien, como «Orden creada» o «Presupuesto aprobado». Se siguieron los diez pasos que describe Khononov (S64), de la exploración libre a los bounded contexts.

| Nota | Color | Qué representa |
|---|---|---|
| Evento de dominio | Naranja | Algo que ya pasó, siempre en pasado |
| Comando | Azul | La acción que pide una persona |
| Actor | Amarillo | Quién la pide |
| Política | Violeta | Una regla que el sistema aplica solo («al aprobarse el presupuesto, iniciar la reparación») |
| Modelo de lectura | Verde | Lo que la persona ve antes de decidir |
| Sistema externo | Rosado | Un servicio de terceros, como WhatsApp |
| Agregado | Crema | El objeto que protege las reglas |
| Punto de dolor | Rojo | Una duda o un vacío por resolver |

*Tabla 5.1. Notas del event storming.*

El modelo tiene **41 eventos**, de la recepción del equipo al fin de la garantía. Salieron de tres fuentes del informe: los estados de las Figuras 9 y 10, las user stories y las reglas de tiempo (vencimientos, recordatorios y retención). El tablero completo, con los diez pasos, está en Miro: [event storming de FixTrack](https://miro.com/app/board/uXjVE_lJu8g=/).

![Línea de tiempo del event storming con puntos de dolor y eventos pivote](../assets/images/fig-150-sw-es-linea.png)

*Figura 150. Event storming: línea de tiempo con puntos de dolor y eventos pivote.*

Los **eventos pivote** (borde negro) marcan el paso de una etapa a otra. Son la primera pista de dónde separar los contextos. Las figuras siguientes detallan cada etapa: de arriba abajo, qué ve la persona, quién actúa, qué ordena o qué regla se cumple, y el evento que resulta.

![Event storming de la recepción del equipo](../assets/images/fig-151-sw-es-recepcion.png)

*Figura 151. Event storming: recepción.*

![Event storming del diagnóstico y la reparación](../assets/images/fig-152-sw-es-diagnostico-reparacion.png)

*Figura 152. Event storming: diagnóstico y reparación.*

![Event storming del presupuesto](../assets/images/fig-153-sw-es-presupuesto.png)

*Figura 153. Event storming: presupuesto.*

![Event storming del recojo y cierre](../assets/images/fig-154-sw-es-recojo.png)

*Figura 154. Event storming: recojo y cierre.*

![Event storming de la garantía, la retención de datos y los avisos](../assets/images/fig-155-sw-es-garantia-avisos.png)

*Figura 155. Event storming: garantía, retención y avisos.*

Un **agregado** es un grupo de objetos que se guardan juntos y se modifican solo a través de uno, la raíz, que hace cumplir las reglas. Cada evento quedó con el agregado que protege su regla, y los agregados que comparten vocabulario y cambian juntos forman un bounded context.

![Eventos agrupados por agregado en repair-orders](../assets/images/fig-156-sw-es-agregados-repair-orders.png)

*Figura 156. Agregados del context repair-orders.*

![Eventos agrupados por agregado en quotes y notifications](../assets/images/fig-157-sw-es-agregados-quotes.png)

*Figura 157. Agregados de los contexts quotes y notifications.*

**Limitación.** Un event storming se hace en un taller con quienes conocen el negocio. Aquí no hubo una sesión presencial ni participaron talleres reales: es un modelo del autor con asistencia de IA, hecho sobre lo investigado en el capítulo 2. Debe validarse con personal de un taller junto con las hipótesis H1 a H8 (sección 2.2).

### 5.1.2 Lo que descubrió el ejercicio

Comparar los eventos con las stories y las pantallas mostró nueve vacíos o contradicciones. Se resolvieron antes de seguir, en el capítulo 3 y en las pantallas:

| # | Vacío encontrado | Decisión | Dónde quedó |
|---|---|---|---|
| H1 | No era claro si aprobar un presupuesto cambia la orden a la vez | Sí: un solo evento, procesado en la misma transacción | TS04, sección 5.2.2 |
| H2 | Un cliente sin correo ni WhatsApp nunca llegaba a los 2 avisos del abandono | Una llamada del taller, registrada, cuenta como aviso | US25, pantalla A5 |
| H3 | No se decía si un aviso fallido cuenta | Cuenta uno por ocasión, si salió por al menos un canal | US25 |
| H4 | No se decía qué pasa si vence un presupuesto adicional | La orden vuelve a «En reparación» con lo ya aprobado | US26, TS19 |
| H5 | La Figura 9 no mostraba el regreso cuando no se aprueba un adicional | Se agregó a la transición | Figura 9 |
| H6 | A6 guardaba borradores que el dominio no conocía | Estado «Borrador» | US13, Figura 10 |
| H7 | No era claro si una reparación por garantía da garantía nueva | Sí, como toda entrega | US39 |
| H8 | Los datos del cliente están en varios contextos al anonimizar | Un evento que atiende cada contexto | NF05 |
| H9 | Un presupuesto pendiente se podía reemplazar sin ninguna story que lo cubriera | Se envía una versión nueva, que anula la anterior | US29 |

*Tabla 5.2. Hallazgos del event storming y su decisión.*

### 5.1.3 Mapa de los siete contexts

| Context | Tipo | Responsabilidad | Agregados | Stories principales |
|---|---|---|---|---|
| repair-orders | Núcleo | Cliente, equipo, orden, estado de ingreso, diagnóstico, historial, entrega y garantía | RepairOrder, Customer | US05–US12, US24, US25, US33, US39 |
| quotes | Núcleo | Presupuestos, versiones, enlaces de aprobación y constancia de la respuesta | Quote | US13–US15, US26–US29 |
| shops | Soporte | Perfil, plazos y página pública del taller | RepairShop | US20, US31, US32 |
| tracking | Soporte | Seguimiento público por código, sin datos personales. Solo lectura | TrackedOrder | US16, US17, US19 |
| customer-portal | Soporte | Cuenta del cliente y órdenes vinculadas | CustomerAccount | US34–US36 |
| iam | Genérico | Usuarios, sesiones, roles, invitaciones y contraseñas | User, StaffInvitation | US21, US22, US38, US41 |
| notifications | Genérico | Bandeja de salida, plantillas, envíos y webhook | OutboxMessage | US18, US30 |

*Tabla 5.3. Bounded contexts de FixTrack.*

El tipo indica dónde conviene poner el esfuerzo. El **núcleo** (*core*) es lo que distingue a FixTrack de otros sistemas: órdenes con constancia y presupuestos que el cliente aprueba. El **soporte** es necesario pero no diferencia al producto. Lo **genérico** se resuelve con soluciones conocidas. IAM son las siglas de *Identity and Access Management*, la gestión de identidades y accesos.

Tres ubicaciones no eran obvias:

- **El diagnóstico va en repair-orders**, aunque su story (US12) pertenece a la épica de presupuestos. Es un hecho de la orden: existe aunque no haya presupuesto, como en un reingreso cubierto por la garantía (US39).
- **Las credenciales de todos van en iam**, tanto las del personal como las de los clientes. Así hay un solo lugar que protege contraseñas y sesiones. customer-portal guarda solo la relación de la persona con sus órdenes.
- **La auditoría no es un context**, sino un servicio compartido. No tiene reglas de negocio propias: los demás contexts le entregan qué pasó y ella solo lo guarda.

## 5.2 Patrones de integración

### 5.2.1 Mapa de contextos

El *context map* (mapa de contextos) muestra cómo se relacionan los contexts y quién se adapta a quién. Los nombres de los patrones son los del catálogo de DDD (S66). Cada flecha va del context que ofrece al que usa; sin etiqueta, el primero publica una interfaz (OHS) y el segundo la traduce a sus propias clases (ACL).

```mermaid
flowchart TB
    IA["iam"]
    SH["shops"]
    NO["notifications"]
    QU["quotes"]
    RO["repair-orders"]
    TR["tracking"]
    CP["customer-portal"]
    IA --> SH
    SH --> QU
    SH --> RO
    IA --> RO
    NO --> QU
    NO --> RO
    QU <-->|"Partnership"| RO
    SH --> TR
    QU --> TR
    RO -->|"Published Language"| TR
    TR --> CP
    RO --> CP
    IA --> CP
    classDef core fill:#006B5F,stroke:#00463E,color:#ffffff
    classDef sup fill:#B45309,stroke:#7C3A06,color:#ffffff
    classDef gen fill:#475569,stroke:#334155,color:#ffffff
    class QU,RO core
    class SH,TR,CP sup
    class IA,NO gen
```

*Figura 158. Mapa de contextos: núcleo en verde, soporte en naranja y genérico en gris.*

Para no cargar la figura, no se dibuja que iam y customer-portal también piden sus correos a notifications. Los servicios externos quedan detrás de un ACL: WhatsApp y el correo en notifications, y Pwned Passwords en iam.

| Patrón | Qué es | Dónde se usa |
|---|---|---|
| Partnership (alianza) | Dos contexts que evolucionan juntos y se coordinan | quotes y repair-orders: una respuesta del cliente cambia los dos a la vez |
| Open Host Service (OHS) | Un context ofrece una interfaz estable para que otros la usen | Las interfaces terminadas en `Facade`, en la carpeta `Contracts/` de cada context: `IShopsFacade`, `IIamFacade`, `IQuotesFacade`… |
| Anticorruption Layer (ACL) | Quien consume traduce lo que recibe a sus propias clases | Interfaces como `IShopSettingsReader` en quotes, que devuelve solo los plazos que necesita. Su implementación, en `Infrastructure/Acl/`, es la que llama a la fachada |
| Published Language | Un formato acordado con el que se publica información | Los eventos de la Tabla 5.5, también en `Contracts/` |
| Shared Kernel (núcleo compartido) | Código que todos comparten y nadie cambia por su cuenta | Shared: `ShopId`, `Money`, `Email`, `PhoneNumber`, `Actor`, `AggregateRoot` |

*Tabla 5.4. Patrones de integración.*

Un context solo puede usar la carpeta `Contracts/` de otro (sección 5.6); nunca sus demás clases ni sus tablas. Cuando necesita un dato, lo pide por la fachada; cuando algo cambia, se entera por un evento.

### 5.2.2 Eventos entre contexts

| Evento | Lo publica | Lo atiende | Qué hace |
|---|---|---|---|
| QuoteSent, AdditionalQuoteSent | quotes | repair-orders | La orden pasa a «Esperando aprobación» |
| QuoteApproved | quotes | repair-orders | Inicia o retoma la reparación con el nuevo total |
| QuoteRejected, ExpiredQuoteClosed | quotes | repair-orders | La orden pasa a «Por devolver» con su motivo |
| AdditionalQuoteRejected, QuoteExpired de un adicional | quotes | repair-orders | La orden vuelve a «En reparación» |
| CustomerContactCorrected | repair-orders | quotes | Anula los enlaces pendientes y envía otros al contacto nuevo |
| Cambios de estado de la orden | repair-orders | tracking, notifications | Actualiza el seguimiento y deja el aviso en la bandeja |
| Cuenta desactivada | iam | repair-orders | Deja sus órdenes «Sin asignar» |
| NotificationSent | notifications | repair-orders | Cuenta el aviso de recojo |
| WhatsAppOptedOut | notifications | repair-orders | Desactiva WhatsApp para ese número en todos los talleres |
| CustomerDataAnonymized | repair-orders | notifications | Borra el destinatario de los avisos ya enviados |

*Tabla 5.5. Eventos que cruzan de un context a otro.*

**Los eventos se procesan antes de confirmar, dentro de la misma transacción.** Una transacción es un grupo de cambios que se guardan todos o ninguno. TS04 exige que el presupuesto y la orden cambien juntos, y el historial de una orden no puede quedar a medias. Microsoft describe esta opción como la más simple con EF Core y una base relacional, y advierte que otros autores prefieren confirmar cada agregado por separado para escalar mejor (S70). FixTrack tiene una sola base de datos y un volumen pequeño, así que gana la consistencia.

**Lo que sale del sistema no va en la transacción.** Un correo no se puede deshacer si la base de datos falla. Por eso el aviso se guarda primero en la bandeja de salida, dentro de la transacción, y un proceso en segundo plano lo envía después (el patrón *transactional outbox*, TS07).

## 5.3 Diagrama de contexto (C4 nivel 1)

El **modelo C4** describe la arquitectura en niveles de detalle, como un mapa que se acerca: contexto, contenedores, componentes y código (S67). Los diagramas se escriben en Structurizr, una herramienta que los genera desde un solo archivo de texto, `diagrams/structurizr/workspace.dsl`, así que un cambio de nombre se refleja en todos.

![Diagrama de contexto C4 de FixTrack](../assets/images/fig-159-sw-c4-1-contexto.png)

*Figura 159. C4 nivel 1: contexto del sistema.*

Tres personas usan FixTrack: el visitante, el personal del taller y el cliente. Hay tres servicios externos: WhatsApp Cloud API y el proveedor de correo entregan los avisos, y Pwned Passwords indica si una contraseña apareció en una filtración (US20). Este último nunca recibe la contraseña, solo los cinco primeros caracteres de su huella (S75).

## 5.4 Diagrama de contenedores (C4 nivel 2)

En C4 un **contenedor** es una pieza que se ejecuta por separado, no un contenedor de Docker.

![Diagrama de contenedores C4 de FixTrack](../assets/images/fig-160-sw-c4-2-contenedores.png)

*Figura 160. C4 nivel 2: contenedores.*

| Contenedor | Tecnología | Qué hace |
|---|---|---|
| Landing page | HTML, CSS, JavaScript, GSAP | Presenta el producto (EP01) |
| Aplicación web | Vue 3, Vite, PrimeVue, Pinia | Pantallas del personal y del cliente |
| API | ASP.NET Core y EF Core sobre .NET 10 | Reglas del negocio y trabajos programados |
| Base de datos | PostgreSQL 16 | Un esquema por bounded context |
| Almacén de archivos | Azure Blob Storage | Fotos de ingreso, documentos firmados y logos |

*Tabla 5.6. Contenedores de FixTrack.*

El API es un **monolito modular**: un solo programa que se despliega entero, dividido por dentro en módulos con límites estrictos. Los microservicios (un programa por context) exigirían coordinar siete despliegues y transacciones repartidas, un costo sin beneficio para un proyecto de una persona. Si un context necesitara separarse, su esquema y sus interfaces ya están aislados.

La vista de despliegue, con los recursos de Azure, se presenta en la sección 6.4.

## 5.5 Diagramas de componentes (C4 nivel 3)

Un **componente** es un grupo de funciones detrás de una interfaz clara, dentro del mismo contenedor (S67). En el API, cada bounded context es un componente. A ellos se suman tres piezas de Shared: *Request Pipeline* (lo que toda petición atraviesa), *Scheduled Jobs* (trabajos programados) y *Audit Log*. El diagrama se parte en cuatro vistas, porque uno solo con todas las flechas no se podría leer.

![Componentes del API y cómo se comunican los módulos de negocio](../assets/images/fig-161-sw-c4-3a-negocio.png)

*Figura 161. C4 nivel 3: cómo se comunican los módulos.*

![Componentes del API que reciben peticiones y trabajos programados](../assets/images/fig-162-sw-c4-3b-entradas.png)

*Figura 162. C4 nivel 3: peticiones y trabajos programados.*

![Componentes del API que generan y envían avisos](../assets/images/fig-163-sw-c4-3c-avisos.png)

*Figura 163. C4 nivel 3: quién genera los avisos y cómo salen.*

![Componentes del API que registran y consultan la auditoría](../assets/images/fig-164-sw-c4-3d-auditoria.png)

*Figura 164. C4 nivel 3: qué queda en la auditoría y quién la consulta.*

La vista dinámica muestra el flujo más importante paso a paso: el cliente aprueba y, en una sola transacción, quedan guardados la respuesta, el cambio de la orden, el seguimiento, el aviso pendiente y la auditoría. El WhatsApp se envía después.

![Vista dinámica C4: el cliente aprueba un presupuesto](../assets/images/fig-165-sw-c4-4-aprobar.png)

*Figura 165. C4 vista dinámica: el cliente aprueba un presupuesto.*

## 5.6 Arquitectura por capas y estructura de los repositorios

El código se divide primero por bounded context y, dentro de cada uno, por capas. Martin Fowler recomienda este orden cuando un sistema crece: módulos del negocio arriba y capas adentro (S77). Así, todo lo de presupuestos está junto en `Quotes/`.

Las capas son cuatro, y las dependencias apuntan hacia el dominio: las reglas del negocio no saben que existe una base de datos ni un API (S70).

```mermaid
flowchart LR
    I["Interfaces<br>API REST"] --> A["Application<br>comandos y consultas"]
    F["Infrastructure<br>datos y servicios"] -->|"implementa"| A
    A --> D["Domain<br>reglas del negocio"]
    F -->|"implementa"| D
    D -->|"publica eventos"| C["Contracts<br>fachada y eventos"]
    A -->|"implementa la fachada"| C
    X["Otro bounded context"] -->|"solo puede usar"| C
    style C fill:#C6F24E,stroke:#4D6700,color:#161E00
    style X stroke-dasharray:5 5
```

*Figura 166. Capas de cada bounded context y su única puerta para los demás.*

| Carpeta | Qué contiene | Qué no puede hacer |
|---|---|---|
| Domain | Agregados, entidades, objetos de valor, eventos y las interfaces que necesita, como las de los repositorios | Usar EF Core, HTTP ni la hora del sistema directamente |
| Application | Comandos (cambian datos), consultas (solo leen), manejadores de eventos y la implementación de la fachada | Contener reglas de negocio |
| Infrastructure | Configuración de EF Core, repositorios, ACL, envío de avisos y almacén de archivos | Decidir si una operación está permitida |
| Interfaces | Controladores REST, validación de la entrada, conversión a JSON y traducción de los errores | Llamar a un repositorio sin pasar por Application |
| Contracts | La fachada y los eventos que cruzan a otros contexts (Tabla 5.5), con datos simples | Usar cualquier otra carpeta del context |
| Resources | Los textos del API en español e inglés | Contener código |

*Tabla 5.7. Responsabilidad de cada carpeta. Contracts y Resources no son capas.*

**Contracts es la única puerta de entrada.** Un context puede usar los `Contracts/` de otro y nada más. Es la misma regla del proyecto de referencia *Modular Monolith with DDD* (S78), y la comprueban pruebas de arquitectura con ArchUnitNET, una biblioteca que analiza el código compilado (S80). Corren en cada push (TS14), junto con la regla de las capas.

**El dominio no escribe textos.** Cuando una regla no se cumple, devuelve un código estable, como `quote.expired`. Interfaces busca ese código en `Resources/` y responde en el idioma del usuario (NF09). Hay un archivo por idioma, por ejemplo `QuoteMessages.es.resx` y `QuoteMessages.en.resx`. Si el navegador pide una variante regional, como `es-PE`, .NET usa el archivo del idioma general, `es` (S79).

```
fixtrack-api/
├─ src/FixTrack.Api/
│  ├─ Shared/                 AppDbContext, pipeline, trabajos, auditoría y Shared Kernel
│  ├─ RepairOrders/
│  │  ├─ Contracts/           fachada y eventos: lo único que otros contexts pueden usar
│  │  ├─ Domain/              Model/ (agregados, valores, eventos) y Repositories/
│  │  ├─ Application/         Commands/, Queries/ y EventHandlers/
│  │  ├─ Infrastructure/      Persistence/ y Acl/ (traduce los Contracts ajenos)
│  │  ├─ Interfaces/          Rest/
│  │  └─ Resources/           textos en español e inglés
│  ├─ Quotes/                 las mismas carpetas
│  ├─ Shops/  Tracking/  CustomerPortal/  Iam/  Notifications/
│  └─ Program.cs
└─ tests/
   ├─ FixTrack.UnitTests/          reglas del dominio
   ├─ FixTrack.IntegrationTests/   API con un PostgreSQL real
   └─ FixTrack.ArchitectureTests/  límites entre capas y contexts

fixtrack-frontend/
└─ src/
   ├─ shared/                 cliente HTTP, idioma, tema y componentes comunes
   ├─ repair-orders/          domain/, application/, infrastructure/ y presentation/
   ├─ quotes/  shops/  tracking/  customer-portal/  iam/
   ├─ locales/                es-419.json y en-US.json
   └─ router.js
```

Cada context tiene solo las carpetas que necesita: shops, por ejemplo, no atiende eventos de otros, así que no tiene `EventHandlers/`. El frontend usa los mismos nombres de context, salvo notifications, que no tiene pantallas propias. En lugar de *Interfaces* tiene *presentation*, con las vistas y los componentes.

## 5.7 Diagramas de clases por bounded context

Los diagramas usan los nombres del lenguaje ubicuo (sección 3.2). El rombo negro significa composición (la parte no existe sin el todo), la flecha punteada, dependencia, y el triángulo, herencia. En naranja, el evento que publica cada método. Los contexts más grandes se dividen en varias figuras; el diagrama completo de cada uno está en `diagrams/classes/`.

### 5.7.1 repair-orders

![Diagrama de clases de RepairOrder con sus objetos de valor](../assets/images/fig-167-sw-cls-repair-orders-orden.png)

*Figura 167. Clases de repair-orders: la orden y sus objetos de valor.*

`RepairOrder` es el agregado principal. Su estado solo cambia con métodos que tienen nombre de negocio (`StartDiagnosis`, `Deliver`), y cada uno comprueba que la transición exista en la Figura 9. No hay un método genérico para asignar un estado cualquiera. Al crearse, la orden copia los plazos del taller (`PickupDays`, `WarrantyDays`); así, si el dueño los cambia después, las órdenes abiertas conservan los suyos (escenario 1 de US31).

![Diagrama de clases de las entidades de la orden](../assets/images/fig-168-sw-cls-repair-orders-entidades.png)

*Figura 168. Clases de repair-orders: entidades que guarda la orden.*

`OrderHistoryEntry` registra los cambios de estado y también los demás hechos que el informe pide conservar: técnico asignado o retirado, avisos de recojo y garantía no cubierta. `Handover` es la constancia de quién recogió el equipo y cuánto se cobró (US11).

![Diagrama de clases de Customer y Device](../assets/images/fig-169-sw-cls-repair-orders-cliente.png)

*Figura 169. Clases de repair-orders: el cliente y su equipo.*

`Consent` separa los tres permisos que exige US05 por la Ley 29733 (S31): el aviso de privacidad, los avisos por WhatsApp y las promociones. Cuando se anonimiza a un cliente, `ContactInfo` desaparece y el resto se conserva.

![Diagrama de clases del servicio y los contratos de repair-orders](../assets/images/fig-170-sw-cls-repair-orders-servicios.png)

*Figura 170. Clases de repair-orders: servicio, repositorios y contratos.*

### 5.7.2 quotes

![Diagrama de clases de Quote](../assets/images/fig-171-sw-cls-quotes-presupuesto.png)

*Figura 171. Clases de quotes: el presupuesto.*

Un `Quote` se edita solo mientras es borrador. Al enviarlo empieza su vigencia y se crea un `ApprovalLink` por cada canal del cliente, para saber después si respondió desde el correo o desde WhatsApp (US14, ES08). `QuoteResponse` guarda la versión y el total que el cliente vio, y si aceptó los repuestos no originales. `Sequence` distingue el presupuesto principal (1) de los adicionales (2, 3…), y `Version` sube cada vez que uno se reemplaza.

![Diagrama de clases del servicio y los contratos de quotes](../assets/images/fig-172-sw-cls-quotes-servicios.png)

*Figura 172. Clases de quotes: servicio, repositorio y contratos.*

### 5.7.3 shops

![Diagrama de clases de shops](../assets/images/fig-173-sw-cls-shops.png)

*Figura 173. Clases de shops.*

`ShopSettings` reúne los valores por defecto que otros contexts leen a través de `IShopsFacade`. La cuenta del dueño la crea iam, a pedido de shops, en la misma transacción del registro (US20).

### 5.7.4 tracking

![Diagrama de clases de tracking](../assets/images/fig-174-sw-cls-tracking.png)

*Figura 174. Clases de tracking.*

`TrackedOrder` es un *read model* (modelo de lectura): una copia de la orden preparada para la pantalla C2, que se actualiza con los eventos de repair-orders. No tiene nombre, teléfono ni correo, así que ni siquiera un error podría mostrarlos (escenario 3 de US16). El presupuesto y los datos del taller no se copian: se piden al momento, para que nunca estén desactualizados.

### 5.7.5 customer-portal

![Diagrama de clases de customer-portal](../assets/images/fig-175-sw-cls-customer-portal.png)

*Figura 175. Clases de customer-portal.*

Hay dos formas de que una orden aparezca en «Mis reparaciones». Las registradas con el correo verificado del cliente se buscan al consultar (US35), así que si el taller corrige un correo mal escrito, la orden deja de verse en la cuenta equivocada. Las vinculadas con su código se guardan en `LinkedOrder` (US36).

### 5.7.6 iam

![Diagrama de clases de usuarios, sesiones e invitaciones](../assets/images/fig-176-sw-cls-iam-usuarios.png)

*Figura 176. Clases de iam: usuarios, sesiones e invitaciones.*

`StaffMember` y `CustomerUser` heredan de `User`. El personal pertenece a un taller y tiene un rol; el cliente no tiene ninguno de los dos. `Session` permite cerrar un acceso al instante, algo que un token por sí solo no puede (sección 5.11.1).

![Diagrama de clases de autenticación y contratos de iam](../assets/images/fig-177-sw-cls-iam-servicios.png)

*Figura 177. Clases de iam: autenticación y contratos.*

### 5.7.7 notifications

![Diagrama de clases de notifications](../assets/images/fig-178-sw-cls-notifications.png)

*Figura 178. Clases de notifications.*

`DedupKey` identifica cada aviso («recordatorio de la orden X»). Si un trabajo se ejecuta dos veces por error, el segundo intento encuentra la misma clave y no envía nada (escenario 2 de TS19).

### 5.7.8 Shared

![Diagrama de clases de Shared](../assets/images/fig-179-sw-cls-shared.png)

*Figura 179. Clases de Shared.*

`IUnitOfWork` (unidad de trabajo) confirma todos los cambios de una petición de una sola vez. `IShopContext` dice qué taller y qué usuario hacen la petición, y es de solo lectura.

## 5.8 Modelo de datos

### 5.8.1 Reglas del modelo

- **Una base de datos y un esquema por context.** Un esquema es una carpeta de tablas con permisos propios. Mantiene separados los contexts sin perder la transacción única que exige TS04.
- **Ninguna clave foránea cruza de un esquema a otro.** Un context guarda solo el identificador de lo que pertenece a otro; en los diagramas aparece con línea punteada y el texto «solo id».
- **Toda tabla de un taller lleva `shop_id`** y está protegida por seguridad por filas (sección 5.10).
- **Una tabla hija apunta al taller y al padre a la vez.** Así es imposible, por ejemplo, colgar una foto del taller A en una orden del taller B.
- **La base de datos también protege las reglas críticas.** El dominio las comprueba primero y da el mensaje claro. La base es la segunda barrera, por si un error del código, o de la IA que lo escribe, se salta la primera.

El esquema completo está en `diagrams/database/schema.sql` y es la base de la primera migración (TS15). Tiene **29 tablas**.

![Mapa de las 29 tablas agrupadas por esquema](../assets/images/fig-180-sw-er-mapa.png)

*Figura 180. Modelo de datos: mapa de las 29 tablas por esquema.*

En las figuras, `PK` es la clave primaria, `FK` la foránea, `UQ` un valor único, `ref` el identificador de otro context, y `?` una columna opcional.

### 5.8.2 Tablas por esquema

![Tablas de clientes, equipos y órdenes](../assets/images/fig-181-sw-er-repair-orders-ordenes.png)

*Figura 181. Modelo de datos: repair_orders, clientes, equipos y órdenes.*

![Tablas del ingreso, diagnóstico, historial y entrega](../assets/images/fig-182-sw-er-repair-orders-detalle.png)

*Figura 182. Modelo de datos: repair_orders, ingreso, diagnóstico, historial y entrega.*

![Tablas de presupuestos](../assets/images/fig-183-sw-er-quotes.png)

*Figura 183. Modelo de datos: quotes.*

![Tablas de shops y tracking](../assets/images/fig-184-sw-er-shops-tracking.png)

*Figura 184. Modelo de datos: shops y tracking.*

![Tablas de customer_portal](../assets/images/fig-185-sw-er-customer-portal.png)

*Figura 185. Modelo de datos: customer_portal.*

![Tablas de iam](../assets/images/fig-186-sw-er-iam.png)

*Figura 186. Modelo de datos: iam.*

![Tablas de notifications y audit](../assets/images/fig-187-sw-er-notifications-audit.png)

*Figura 187. Modelo de datos: notifications y audit.*

### 5.8.3 Reglas que protege la base de datos

| Regla | Story | Cómo la protege |
|---|---|---|
| Solo existen las transiciones de la Figura 9 | US09, TS02 | Lista de pares permitidos en `order_history`, y el estado de la orden debe ser siempre el último del historial |
| Un equipo no tiene dos órdenes activas | US06 | Índice único que ignora las órdenes cerradas |
| Un presupuesto enviado no se altera | ES07 | *Trigger* (función que la base ejecuta ante un cambio) que solo permite editar borradores |
| No se aprueba uno vencido, ni con otro total o versión, ni sin aceptar los repuestos no originales | US14, US28 | *Trigger* que revisa la respuesta antes de guardarla |
| Un presupuesto aprobado siempre tiene su constancia | ES08 | Comprobación al confirmar la transacción |
| El abandono exige 30 días y 2 avisos | US25 | Restricción en la orden |
| La auditoría, el historial y el estado de ingreso no se modifican | NF07, US24 | Sin permiso de cambio y con un *trigger* que lo impide |
| El API no borra datos | NF07 | Su usuario no tiene permiso de borrado, salvo en los ítems de un borrador |

*Tabla 5.8. Reglas protegidas en la base de datos.*

## 5.9 Diseño del API

El API es REST: cada dirección representa un recurso del dominio y el método HTTP dice qué se hace con él. Todas empiezan por `/api/v1`, y se documentan con OpenAPI (TS06).

| Convención | Regla |
|---|---|
| Nombres | En inglés, en plural y con guiones: `/repair-orders` |
| Errores | Problem Details, RFC 9457 (S42), con un código estable y el texto en el idioma de `Accept-Language` |
| Listas | Páginas de 20: `?page=1&status=InRepair&search=A54` |
| Cambios simultáneos | Cada orden y presupuesto tiene un número de versión (`row_version`); si otra persona lo cambió antes, el API responde 409 |
| Tokens de un solo uso | Se envían en el cuerpo de la petición y no en la dirección, para que no queden en los registros (ASVS 14.2.1) |
| Taller | Nunca se recibe del cliente: sale del token (TS10) |

*Tabla 5.9. Convenciones del API.*

| Método y ruta | Quién | Stories |
|---|---|---|
| **iam** | | |
| `POST /authentication/sign-up` · `sign-in` · `refresh` · `sign-out` | Público | US20, US21, US34, TS05 |
| `POST /password-resets` · `PUT /password-resets` | Público | US38 |
| `PUT /users/me/password` · `PATCH /users/me` | Personal o cliente | US41, US23 |
| `GET /staff-members` · `PATCH /staff-members/{id}` | Dueño | US22 |
| `POST /staff-invitations` · `DELETE /staff-invitations/{id}` | Dueño | US22 |
| `POST /staff-invitations/acceptances` | Público, con token | US22 |
| **shops** | | |
| `GET /shops/{slug}` | Público | US32, TS11 |
| `GET /shops/me` · `PUT /shops/me/profile` · `PUT /shops/me/settings` · `PUT /shops/me/logo` | Dueño | US31 |
| **repair-orders** | | |
| `GET /customers` · `POST /customers` · `POST /customers/{id}/devices` | Recepcionista o dueño | US05 |
| `PUT /customers/{id}/contact` | Personal | US05 |
| `POST /customers/{id}/erasure-requests` | Dueño | NF05 |
| `POST /repair-orders` | Recepcionista o dueño | US06, TS01 |
| `GET /repair-orders` · `GET /repair-orders/{id}` | Personal | US07, US08 |
| `PUT /repair-orders/{id}/intake-condition` · `POST …/intake-notes` · `POST …/intake-photos` | Recepcionista o dueño | US24, TS18 |
| `PATCH /repair-orders/{id}/status` | Según la transición | US09, US25, TS02 |
| `PUT /repair-orders/{id}/technician` | Recepcionista o dueño | US10 |
| `PUT /repair-orders/{id}/diagnosis` · `PUT …/warranty-decision` | Técnico o dueño | US12, US39 |
| `POST /repair-orders/{id}/deliveries` · `POST …/returns` · `POST …/pickup-calls` | Recepcionista o dueño | US11, US25 |
| `POST /repair-orders/{id}/tracking-codes` · `POST …/warranty-returns` | Recepcionista o dueño | US33, US39 |
| `GET /repair-orders/{id}/audit-log` | Dueño | US37 |
| **quotes** | | |
| `POST /repair-orders/{id}/quotes` · `PUT /quotes/{id}` · `PATCH /quotes/{id}/status` | Técnico o dueño | US13, US26, US29, TS04 |
| `POST /quotes/{id}/approval-links` · `POST /quotes/{id}/in-person-responses` | Recepcionista o dueño | US27, US28 |
| `POST /approval-links/lookups` · `POST /quote-responses` | Público, con token | US14, US15, TS08 |
| **tracking** | | |
| `GET /tracking/{code}` | Público, con código | US16, TS03 |
| `POST /tracking/{code}/approval-links` · `PUT /tracking/{code}/notice-language` | Público, con código | US27, NF09 |
| **customer-portal** | | |
| `POST /customer-accounts` · `POST /customer-accounts/verifications` | Público | US34, TS20 |
| `GET /customer-accounts/me/repairs` | Cliente | US35, TS20 |
| `POST /customer-accounts/me/link-requests` · `POST …/link-requests/{id}/confirmations` | Cliente | US36, ES10 |
| **notifications** | | |
| `GET /webhooks/whatsapp` · `POST /webhooks/whatsapp` | Meta, con firma | TS12, ES13 |
| `POST /notices/unsubscriptions` | Público, con token | US18 |
| **Shared** | | |
| `GET /health` | Público | TS13 |

*Tabla 5.10. Endpoints del API, con el context que los atiende.*

`PATCH …/status` sirve para las transiciones simples. La entrega, la devolución y la llamada tienen su propio recurso porque además crean una constancia.

| Código | Cuándo |
|---|---|
| 400 | Datos inválidos, con la lista de campos |
| 401 | Sin token, vencido o con la sesión cerrada |
| 403 | El rol no permite la acción (ES04) |
| 404 | No existe, o pertenece a otro taller: la respuesta es la misma, para no revelar nada (ES09) |
| 409 | Una regla del negocio lo impide, como una transición que no está en la Figura 9 |
| 410 | El enlace de un solo uso ya no vale (TS08) |
| 429 | Demasiados intentos, con el tiempo de espera |

*Tabla 5.11. Códigos de error.*

## 5.10 Diseño multi-tenant

*Multi-tenant* significa que muchos talleres comparten el mismo sistema sin verse entre sí. El riesgo principal es que una consulta olvide filtrar por taller. FixTrack pone tres barreras independientes, para que un olvido no baste:

1. **El token.** El taller sale solo del token validado, nunca de la dirección ni del cuerpo de la petición.
2. **EF Core.** Un filtro global agrega `shop_id` a todas las consultas (S69).
3. **PostgreSQL.** La **seguridad por filas** (*Row-Level Security*, RLS) es una regla de la propia base de datos: aunque llegue una consulta sin filtro, solo devuelve las filas del taller de la petición (S68).

```mermaid
sequenceDiagram
    participant W as Aplicación web
    participant P as Request Pipeline
    participant M as Módulo
    participant D as PostgreSQL
    W->>P: Petición con JWT
    P->>P: Valida firma, vigencia y sesión
    P->>D: Abre la transacción y fija app.shop_id
    P->>M: Dirige la petición (IShopContext)
    M->>D: Consulta con el filtro global
    D->>D: RLS descarta las filas de otro taller
    D-->>M: Solo filas del taller
    M->>D: Guarda, audita y confirma
    M-->>W: Respuesta
    Note over D: Al terminar la transacción,<br>app.shop_id se borra solo
```

*Figura 188. Una petición con sus tres barreras de aislamiento.*

El taller se fija **por transacción** y no por conexión. Las conexiones se reutilizan entre peticiones, así que un valor que quedara guardado en la conexión podría pasar al taller siguiente (S39). La regla en la base de datos es una línea por tabla:

```sql
ALTER TABLE repair_orders.repair_orders FORCE ROW LEVEL SECURITY;
CREATE POLICY own_rows ON repair_orders.repair_orders TO fixtrack_api
  USING (shop_id = shared.current_shop_id())
  WITH CHECK (shop_id = shared.current_shop_id());
```

`FORCE` aplica la regla también al dueño de las tablas, que por defecto se la salta (S68). Si no hay taller fijado, la función devuelve un valor nulo y no se ve ninguna fila (escenario 2 de NF10).

| Rol de la base de datos | Para qué | Qué no puede |
|---|---|---|
| fixtrack_owner | Migraciones | Atender peticiones |
| fixtrack_api | Peticiones | Ver filas de otro taller ni borrar datos, salvo los ítems de un borrador |
| fixtrack_jobs | Trabajos programados (TS19) y webhook de WhatsApp | Cambiar la auditoría ni el historial |
| fixtrack_gate | Funciones de entrada | Leer más que las columnas que necesita cada función |

*Tabla 5.12. Roles de la base de datos.*

**Funciones de entrada.** Algunas peticiones llegan antes de saber de qué taller son: un código de seguimiento, un enlace de aprobación o un inicio de sesión. Para ellas hay once funciones, como `tracking.find_by_code`, que buscan por una clave exacta y devuelven lo mínimo. Se ejecutan con el rol `fixtrack_gate`, que solo puede leer esas columnas. Es la única forma de leer datos de un taller sin haberlo fijado antes.

## 5.11 Seguridad

La referencia es el nivel 2 de ASVS 5.0 (S35), el estándar de OWASP para verificar la seguridad de una aplicación, que ya exige NF11. Aquí se explica cómo se cumple en el inicio de sesión, qué control responde a cada amenaza y qué riesgos se aceptan.

### 5.11.1 Inicio de sesión y sesiones

```mermaid
sequenceDiagram
    participant W as Aplicación web
    participant A as iam
    participant D as PostgreSQL
    W->>A: Correo y contraseña
    A->>D: Busca la cuenta y sus intentos fallidos
    A->>A: Compara con Argon2id
    A->>D: Crea la sesión (12 horas como máximo)
    A-->>W: JWT de 15 minutos y cookie de refresco
    Note over W,A: Cada 15 minutos
    W->>A: Cookie de refresco
    A->>D: Marca el token como usado y crea otro
    A-->>W: JWT y cookie nuevos
    Note over A,D: Si llega un token ya usado,<br>se revoca toda la sesión
```

*Figura 189. Inicio de sesión y renovación de la sesión.*

Un **JWT** (*JSON Web Token*) es un pase firmado que el API puede comprobar sin consultar la base de datos. Su desventaja es que sigue valiendo hasta que vence, aunque el usuario haya cerrado sesión. Por eso el de FixTrack lleva el id de su sesión y el API la revisa en cada petición: cerrar sesión, desactivar una cuenta o cambiar un rol tiene efecto inmediato, como piden ASVS 7.4.1 y 7.4.2 (S35).

El **refresh token** (token de refresco) sirve para pedir otro JWT sin volver a escribir la contraseña. Se usa una sola vez y se reemplaza por otro. Si aparece uno ya usado, alguien lo copió, y se cierra toda la sesión (S74). La sesión termina a los 30 minutos sin actividad, el máximo que OWASP sugiere para aplicaciones de bajo riesgo (S76), o a las 12 horas, lo que dura una jornada de trabajo. Se permiten varias sesiones a la vez, por ejemplo en la computadora y en el celular.

### 5.11.2 Controles

| Amenaza | Control en el diseño | Story |
|---|---|---|
| Adivinar contraseñas | 15 caracteres como mínimo (S29), lista de contraseñas filtradas, espera progresiva por cuenta y límite por IP | US20, ES01 |
| Ver datos de otro taller | Las tres barreras de la sección 5.10 (S39, S43) | ES09, NF10 |
| Subir de rol | Permisos por rol en cada endpoint, denegado por defecto (S36) | ES04 |
| Adivinar códigos o enlaces | 65 bits en el código, 128 en el enlace, y límite por IP | ES02, TS08 |
| Responder un presupuesto ajeno | La respuesta exige el enlace enviado al contacto; de él se guarda solo su *hash* (una huella que no se puede revertir) | ES03 |
| Vincular una orden ajena | Código de 6 dígitos que vence en 10 minutos; 5 fallos bloquean la orden 1 hora | ES10 |
| Negar una aprobación | Constancia con versión, total, canal, fecha e IP o firma, que no se puede cambiar | ES08 |
| Archivos maliciosos | Se comprueba el contenido real, se reprocesa la imagen y se guarda fuera del servidor web (S38) | ES12, TS18 |
| Webhook falso | Firma de Meta verificada y cada evento procesado una sola vez | ES13 |
| Robo de la base de datos | Las contraseñas se guardan con Argon2id (S37) y los tokens como *hash* | NF03, TS08 |
| Robo de secretos | Claves en Azure Key Vault, nunca en el repositorio | NF11 |
| Datos personales en los registros | Sin correos, teléfonos ni tokens completos en los *logs* | NF12 |

*Tabla 5.13. Amenazas y controles.*

El código de 10 minutos y 6 dígitos cumple los límites de ASVS 6.5.4 y 6.5.5. Como 6 dígitos son pocos, se guarda con una clave secreta (HMAC) y no con un hash simple, que se podría probar completo en segundos.

### 5.11.3 Riesgos aceptados

NF11 permite dejar un requisito sin cumplir si se documenta el motivo. Estos son los conocidos en el diseño; la lista completa se revisa en cada release.

| Requisito | Qué falta | Por qué se acepta | Qué lo reduce | Cuándo se revisa |
|---|---|---|---|---|
| ASVS 6.3.3 (nivel 2) | Segundo factor al iniciar sesión | Es un proyecto de portafolio, sin talleres ni clientes reales | Contraseñas de 15 caracteres o más, lista de filtradas, espera progresiva y sesiones de 12 horas | Antes de que lo use el primer taller real; el dueño sería el primero en tenerlo |
| ASVS 7.5.2 (nivel 2) | Una pantalla para ver y cerrar cada sesión abierta | Agrega una pantalla de poco uso en un taller pequeño | Cambiar o restablecer la contraseña cierra las demás sesiones, y el dueño puede desactivar cuentas | Después de la versión v1.0.0 |

*Tabla 5.14. Riesgos de seguridad aceptados.*

## 5.12 Decisiones de arquitectura

Un ADR (*Architecture Decision Record*) resume una decisión, su motivo y lo que cuesta. Sirve para que, meses después, se entienda por qué se eligió un camino.

| # | Decisión | Motivo | Alternativa descartada | Costo |
|---|---|---|---|---|
| ADR-01 | Monolito modular con un módulo por bounded context | Una persona, un despliegue, límites claros | Microservicios | Los módulos escalan juntos |
| ADR-02 | Una base de datos con un esquema por context | TS04 necesita una sola transacción | Una base por context | Los límites se cuidan con pruebas, no con servidores separados |
| ADR-03 | Un solo `AppDbContext` en Shared, con la configuración de cada módulo en su carpeta | `SaveChanges` confirma todo junto y hay un solo historial de migraciones | Un `DbContext` por módulo, que obliga a compartir conexión y transacción a mano (S69) | Shared conoce todas las tablas; la prueba de arquitectura impide que un módulo use las de otro |
| ADR-04 | Eventos de dominio procesados antes de confirmar | Nada queda a medias (S70) | Eventos por mensajería | Un manejador lento retrasa la petición |
| ADR-05 | Bandeja de salida en la misma base de datos | Ningún aviso se pierde ni se envía sin que el cambio se guarde | Enviar durante la petición | El aviso sale unos segundos después |
| ADR-06 | Aislamiento con filtro de EF Core y RLS forzado | Un olvido en el código no filtra datos | Solo el filtro | Hay que fijar el taller en cada transacción |
| ADR-07 | JWT corto con sesión revocable | Cerrar sesión tiene efecto inmediato | JWT sin estado | Una consulta más por petición |
| ADR-08 | tracking como copia de lectura sin datos personales | Una vista pública que no puede filtrar lo que no tiene | Leer la orden directamente | Hay que mantener la copia al día con eventos |
| ADR-09 | Las reglas críticas también en la base de datos | Segunda barrera ante errores del código | Solo en el dominio | Algunas reglas se escriben dos veces |
| ADR-10 | .NET 10, EF Core 10 y PostgreSQL 16 | .NET 10 tiene soporte largo hasta noviembre de 2028 (S69) y Azure admite PostgreSQL 16 (S71) | Versiones sin soporte largo | Actualizar antes de esa fecha |
| ADR-11 | Un solo proyecto de .NET, con una carpeta por context | Una sola persona mantiene el código, y mover una clase no exige cambiar referencias | Separar en proyectos, como S70 y S78; con dos por módulo serían unos 16 | El compilador no protege los límites; lo hacen las pruebas de arquitectura |
| ADR-12 | Correo con Gmail SMTP, y Resend cuando haya un dominio propio | Gratis y llega a cualquier destinatario sin dominio (S89) | Resend desde el inicio: sin dominio verificado solo envía al correo de la cuenta (S90) | El remitente es una dirección de Gmail, y no se sabe si un correo rebota |
| ADR-13 | Trabajos programados dentro del API; al despertar, ejecuta los pendientes | Un solo despliegue, y funciona con el plan gratuito | Azure Functions con temporizador: otra pieza que desplegar y vigilar | Con el plan F1 un aviso puede salir tarde; con B1 no ocurre |

*Tabla 5.15. Decisiones de arquitectura.*

ADR-12 y ADR-13 dependen del despliegue y se explican en las secciones 6.4.5 y 6.4.6.

## 5.13 Comprobación del diseño

El diseño se comprobó antes de programar, para no trasladar errores al código:

| Qué se comprobó | Cómo | Resultado |
|---|---|---|
| Que la base de datos cumple las stories | 91 pruebas, 107 casos en total, en un PostgreSQL 16 real, cada una ligada a su story (`diagrams/database/test_schema.py`) | Todas aprobadas |
| Que las pruebas detectan errores | Se quitaron 40 protecciones del esquema, una por una* | Las pruebas fallaron en los 40 casos |
| Que los eventos siguen los ciclos de vida | 17 comprobaciones contra las Figuras 9 y 10, con 20 000 órdenes simuladas* | Todas aprobadas |
| Que los diagramas coinciden entre sí | Comparación automática de eventos, clases, columnas, estados y relaciones* | Sin diferencias |
| Que ninguna story queda fuera | Cada una de las 88 tiene un componente asignado (Anexo B) | 63 tienen además una prueba en la base de datos |

*Tabla 5.16. Comprobación del diseño.*

Las comprobaciones con asterisco (*) se hicieron una sola vez, al terminar el diseño, y sus scripts no están en el repositorio. Las de la base de datos sí se conservan, porque serán la base de las pruebas de integración del API.

**Lo que no cubre.** Todavía no hay código. Las reglas que viven en C#, como los permisos por rol, los límites por IP y el cálculo del cobro, se probarán al programar cada story. Las 25 stories sin prueba en la base de datos son de interfaz, infraestructura o proceso, o dependen de ese código.
