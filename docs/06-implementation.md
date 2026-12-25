# Capítulo 6. Implementation & Delivery

Este capítulo explica cómo se construye y se publica lo diseñado en el capítulo 5: qué camino sigue una story, cuándo está terminada, dónde corre cada parte, cuánto cuesta y en qué orden se programa. La adaptación de Scrum a una sola persona y las reglas para usar IA están en las secciones 1.4.3 y 1.4.5.

## 6.1 Forma de trabajo

Cada story sigue el mismo camino, de Jira hasta la nube:

```mermaid
flowchart LR
    A["Jira"] --> B["Rama"] --> C["Pruebas<br>y código"] --> D["Revisión<br>y CI"] --> E["Demo"]
    D -->|"falla"| C
```

*Figura 190. Camino de una story, de Jira a la demo.*

| Paso | Qué se hace | Dónde queda |
|---|---|---|
| Elegir | Se toma la primera story del sprint que cumple la Definition of Ready. Solo hay una en curso a la vez | Jira, «En curso» |
| Ramificar | Se crea una rama con la clave de la story | `feature/ft-29-create-repair-order` |
| Probar primero | Cada escenario «Dado que / cuando / entonces» se convierte en una prueba que todavía falla | Carpeta de pruebas |
| Implementar | Se escribe el código mínimo que hace pasar las pruebas y luego se ordena | Commits pequeños |
| Revisar | El autor lee todo el cambio. Lo sensible se revisa línea por línea (sección 1.4.5) | Pull request |
| Integrar | El pipeline comprueba el cambio y, si pasa, se fusiona a `develop` | GitHub Actions |
| Cerrar | Se prueba en la demo y se verifica la Definition of Done | Jira, «Listo» |

*Tabla 6.1. Pasos de una story.*

**Un defecto también es trabajo visible.** Si se encuentra en la story en curso, se corrige ahí mismo. Si está en algo ya terminado, se crea un *bug* en Jira con los pasos para repetirlo y una prueba que lo detecte, para que no vuelva.

## 6.2 Definition of Ready y Definition of Done

La **Definition of Ready** (definición de listo para empezar) evita comenzar una story que no se entiende. No es parte de la Guía Scrum; es un acuerdo de este proyecto. La **Definition of Done** (definición de terminado) sí lo es: describe la calidad que debe tener el incremento (S81).

**Una story está lista para empezar cuando:**

- tiene su texto «Como / quiero / para» y sus escenarios, sin dudas abiertas;
- mide 5 story points o menos;
- su pantalla está diseñada en el capítulo 4, si tiene una;
- se sabe qué clases, tablas y endpoints toca (Anexo B);
- las stories de las que depende están terminadas.

**Una story está terminada cuando:**

| Criterio | Cómo se comprueba |
|---|---|
| Todos sus escenarios funcionan | Una prueba automática por escenario; si no es posible, una prueba manual anotada en Jira |
| El código es sano | Compilación, linters (revisores de estilo) y análisis estático sin errores (NF13) |
| Está probada | Cobertura de al menos 80 % en Domain y Application (NF13) |
| Respeta la arquitectura | Pasan las pruebas de límites entre capas y contexts (sección 5.6) |
| Es segura | Sin secretos en el código ni dependencias con vulnerabilidades altas o críticas. Si lee o escribe datos de un taller, tiene su prueba cruzada (NF10) |
| Se entiende en dos idiomas | Los textos nuevos están en español e inglés (NF09) |
| Es accesible | Se usa con teclado y pasa axe, un revisor automático de accesibilidad, si tiene pantalla (NF01) |
| Está revisada | El autor leyó todo el cambio y puede explicarlo |
| Está integrada | Fusionada a `develop` y comprobada en la demo |
| Está documentada | OpenAPI actualizado, y el informe también si cambió una decisión |

*Tabla 6.2. Definition of Done de una story.*

**Un sprint está terminado** cuando sus stories cumplen la tabla anterior y la demo funciona de principio a fin. **Un release está terminado** cuando, además, pasó la lista ASVS 5.0 nivel 2 y el escaneo con OWASP ZAP (NF11), se probó restaurar un respaldo (NF06) y tiene su etiqueta y sus notas de versión. NF06 y NF11 están en los Sprints 8 y 9; antes de ellos, cada release anota lo que todavía no puede comprobar.

## 6.3 GitFlow y convenciones

GitFlow es un modelo de ramas de Vincent Driessen (S82). Separa el trabajo en curso de lo publicado, y sirve cuando el producto sale por versiones, como aquí.

| Rama | Para qué sirve | Nace de | Se fusiona en |
|---|---|---|---|
| `main` | Solo versiones publicadas. Cada fusión lleva una etiqueta | — | — |
| `develop` | Integra las stories terminadas. Se publica en la demo | `main` | — |
| `feature/ft-29-create-repair-order` | Una story | `develop` | `develop` |
| `release/0.1.0` | Preparar una versión: solo correcciones y notas | `develop` | `main` y `develop` |
| `hotfix/0.1.1` | Corregir algo urgente ya publicado | `main` | `main` y `develop` |

*Tabla 6.3. Ramas de cada repositorio.*

**Commits.** Siguen Conventional Commits (S83): un tipo, el módulo entre paréntesis y qué cambia, en inglés. Por ejemplo, `feat(quotes): reject answers to expired quotes`. Los tipos son `feat`, `fix`, `test`, `refactor`, `docs`, `build`, `ci` y `chore`. Cada commit trata un solo tema y deja el proyecto compilando.

**Pull requests.** Uno por story, con la clave de Jira, qué cambia y cómo se probó. Se fusiona con un *merge commit*, que conserva los commits de la rama. `main` y `develop` están protegidas: no aceptan push directo ni fusiones con el pipeline en rojo (S84). No se exige la aprobación de otra persona porque el autor trabaja solo y GitHub no permite aprobar un pull request propio; lo compensan la lectura completa del cambio y los controles automáticos.

**Versiones.** Siguen Semantic Versioning (S85): mayor, menor y corrección. Mientras el número empieza en 0, el producto está en desarrollo y puede cambiar. Los repositorios de landing, frontend y API comparten el número, para saber qué versiones funcionan juntas. `fixtrack-docs` tiene su propia numeración.

## 6.4 Despliegue en Azure

Todo FixTrack corre en Azure, con la suscripción para estudiantes del autor (sección 1.3).

### 6.4.1 Dónde corre cada parte

| Parte | Servicio | Región |
|---|---|---|
| Landing y aplicación web | Static Web Apps, plan Free | West US 2 |
| API y trabajos programados | App Service en Linux, plan F1 o B1 | Chile Central |
| Base de datos | PostgreSQL Flexible Server, B1ms | Chile Central |
| Fotos, firmas y logos | Blob Storage | Chile Central |
| Copia diaria | Blob Storage | West US 2 |
| Secretos y monitoreo | Key Vault y Application Insights | Chile Central |

*Tabla 6.4. Servicios de Azure y su región.*

Azure for Students solo permite crear recursos en unas pocas regiones, distintas para cada suscripción (S86). La del proyecto admite cinco: Chile Central, Brazil South, Canada Central, West US 2 y West US 3. Se consultaron con Azure CLI el 24 de diciembre de 2026.

- **Chile Central** es la más cercana a Lima. Ofrece los planes F1, B1 y B1ms. El API y la base de datos están juntos porque cada petición hace varias consultas.
- **West US 2** es la única de las cinco que admite Static Web Apps (S87). La distancia no afecta: los archivos se reparten por todo el mundo (S87).
- La copia diaria queda en otra región, para que una falla en Chile Central no se lleve también el respaldo.

![Despliegue en Azure: navegador, Static Web Apps, App Service y servicios externos](../assets/images/fig-191-sw-c4-5a-acceso.png)

*Figura 191. C4 despliegue: usuarios y servicios externos.*

![Despliegue en Azure: API, base de datos, archivos, secretos, monitoreo y respaldo](../assets/images/fig-192-sw-c4-5b-datos.png)

*Figura 192. C4 despliegue: datos, secretos y monitoreo.*

### 6.4.2 Entornos

| Entorno | Para qué | Dónde | Datos |
|---|---|---|---|
| Local | Programar y probar | PC del autor, con PostgreSQL 16 en Docker | Semilla ficticia (TS15) |
| Demo | Mostrar cada sprint. Se publica con cada fusión a `develop` | Azure | Ficticios |
| Producción | La versión publicada. Se publica con cada release en `main` | Azure | Ficticios, mientras no haya un taller real |

*Tabla 6.5. Entornos.*

Demo y producción comparten el plan de App Service y el servidor de base de datos para no duplicar el costo, pero tienen aplicaciones, bases de datos, usuarios y claves distintas. Antes de atender a un taller real, producción debe tener su propio servidor. En local, los correos no salen: los captura Mailpit, una bandeja de prueba.

### 6.4.3 Integración y despliegue continuos

La **integración continua** (CI) comprueba cada cambio; el **despliegue continuo** (CD) lo publica sin pasos manuales. Ambos usan GitHub Actions, gratis en repositorios públicos (S53).

```mermaid
flowchart LR
    A["Comprobar"] --> B["Migrar"] --> C["Publicar"] --> D["Verificar"]
    D -->|"falla"| E["Volver a la<br>versión anterior"]
```

*Figura 193. Pipeline de integración y despliegue.*

1. **Comprobar.** Compila, corre las pruebas con un PostgreSQL real, mide la cobertura y busca vulnerabilidades y secretos (TS14, NF13).
2. **Migrar.** Aplica las migraciones con un usuario de base de datos que solo tiene el pipeline. Una migración agrega primero y borra en un release posterior, para que la versión anterior siga funcionando.
3. **Publicar.** Sube el mismo paquete que pasó las pruebas, con su número de versión.
4. **Verificar.** Llama a `GET /api/v1/health`. Si no responde bien, vuelve a publicar el paquete anterior y avisa (TS17). El plan B1 no tiene *deployment slots*, que son copias para cambiar de versión sin corte, así que puede haber una interrupción breve.

El pipeline entra a Azure con **OpenID Connect**: GitHub presenta un token de corta duración y Azure lo acepta solo si viene de este repositorio. Así no se guarda ninguna contraseña de Azure en GitHub (S88). Se usa una identidad administrada, que se crea dentro de la suscripción y no requiere permisos del directorio de la universidad.

### 6.4.4 Secretos

| Secreto | Dónde vive |
|---|---|
| Firma del JWT, claves de WhatsApp, correo y base de datos | Key Vault. El API los lee con su identidad administrada |
| Secretos del entorno local | `user-secrets` de .NET, fuera del repositorio |
| Identificadores de Azure para el pipeline | Secretos del entorno en GitHub |

*Tabla 6.6. Dónde se guarda cada secreto.*

Ninguno se escribe en el código, en Jira ni en una conversación con la IA. Si uno se filtra, se reemplaza de inmediato y se anota en la bitácora de incidentes (NF08); borrar el commit no basta, porque alguien pudo copiarlo.

### 6.4.5 Trabajos programados

Los trabajos vencen presupuestos, recuerdan recojos, anonimizan datos y envían la bandeja de salida (TS19, TS07). Corren dentro del API (ADR-13), y su comportamiento depende del plan:

- **F1 (gratis):** la aplicación se detiene tras 20 minutos sin visitas (S71). Al despertar, revisa qué trabajos quedaron pendientes y los ejecuta. Un aviso puede salir tarde, pero no se pierde, porque está guardado en la base de datos.
- **B1:** con *Always On* la aplicación no se detiene, y los trabajos corren a su hora.

En ambos casos, un presupuesto vencido no se puede aprobar aunque el trabajo no haya corrido: la base de datos compara la fecha al recibir la respuesta. Si hubiera dos copias del API, un candado en PostgreSQL permite que solo una ejecute cada trabajo.

### 6.4.6 Correo

El correo sale por **Gmail SMTP** (ADR-12). SMTP es el protocolo estándar para enviar correo. Se usa una cuenta creada solo para FixTrack, con verificación en dos pasos y una *app password*, una clave que solo sirve para una aplicación. El límite es de 500 correos al día (S89), suficiente para la demo.

Tiene dos limitaciones: los correos salen de una dirección de Gmail, no de FixTrack, y la aplicación no se entera si uno rebota. Cuando haya un dominio propio, se cambia a **Resend**, cuyo plan gratuito permite 3000 correos al mes y 100 al día; sin dominio verificado, Resend solo deja enviar al correo de la propia cuenta (S90). El cambio afecta a una clase, `EmailSender`, y a la configuración.

### 6.4.7 Dominio y sesión

Sin dominio propio, la aplicación y el API quedan en direcciones de Azure que el navegador considera sitios distintos. La cookie que renueva la sesión es `SameSite=Strict` (NF14), y el navegador no la envía entre sitios distintos (S91). La consecuencia es que **en la nube, sin dominio, hay que volver a ingresar al recargar la página o a los 15 minutos**. En local no ocurre.

No se debilita la cookie para evitarlo. La solución es un dominio con dos subdominios, `app.` y `api.`, que cuentan como el mismo sitio. El plan F1 no admite dominios propios (S92), así que ambos cambios van juntos: **dominio y plan B1, a más tardar antes de v1.0.0**. En el informe se usa `fixtrack.pe` como ejemplo; el nombre final depende de su disponibilidad.

### 6.4.8 Respaldo y recuperación

| Falla | Qué se hace | Pérdida máxima |
|---|---|---|
| Se borra o daña un dato | Azure guarda respaldos automáticos y permite volver a un momento de los últimos 7 días (S71) | Minutos |
| Se pierde el servidor o la región | Se restaura la copia diaria de West US 2 (NF06) | 24 horas |
| Una versión sale mal | Se publica el paquete anterior; la base de datos no se revierte | Ninguna |

*Tabla 6.7. Recuperación ante fallas.*

La copia diaria la hace un flujo de GitHub Actions a las 03:00: abre el acceso a la base solo mientras copia, cifra el archivo y lo sube. Una tarea programada en GitHub puede retrasarse, y se desactiva en repositorios públicos sin actividad durante 60 días (S84). Por eso el monitoreo avisa si pasan más de 24 horas sin una copia nueva. Al terminar cada sprint, desde que exista NF06, se restaura una copia en un entorno limpio y se anota el resultado.

## 6.5 Costos

Precios en dólares, sin impuestos, consultados el 24 de diciembre de 2026. El crédito de Azure for Students es de 100 USD por 12 meses (S48).

| Servicio | Desarrollo | Demo con cliente y v1.0.0 |
|---|---|---|
| Landing y aplicación | 0 | 0 |
| API | 0 (F1) | 13.14 al mes (B1) |
| Base de datos | 0 durante 12 meses, si la suscripción incluye las 750 horas gratis | Igual |
| Fotos y copias | 0 hasta 5 GB durante 12 meses | Igual |
| Secretos y monitoreo | Según uso; se espera menos de 1 | Según uso; se espera menos de 1 |
| GitHub Actions | 0 | 0 |
| Correo | 0 (Gmail) | 0 (Gmail o Resend) |
| WhatsApp | 0 con el número de prueba (S47) | 0 con el número de prueba |
| Dominio | No se usa | Gratis el primer año con el GitHub Student Developer Pack, si se obtiene (S93) |

*Tabla 6.8. Costo por etapa.*

**El crédito alcanza para unos 7 meses de B1** (100 ÷ 13.14 = 7.6), no para un año. Por eso el plan B1 se activa para las demos y la versión final, y se vuelve a F1 cuando no se usa.

Dos datos están por confirmar en el Sprint 0, antes de crear cada recurso:

- **El precio en Chile Central.** 13.14 USD es el precio de lista en Estados Unidos (S92) y puede variar por región.
- **Las horas gratis de PostgreSQL.** Son para clientes nuevos de Azure (S48). Si no se aplican, la base de datos también consume el crédito; en ese caso se apaga cuando no se usa.

**Control del gasto.** Se crean alertas de presupuesto al 25, 50 y 80 % del crédito antes de crear cualquier otro recurso. Una alerta avisa, pero no detiene el gasto. La suscripción no tiene tarjeta asociada, así que no hay un cobro inesperado: si el crédito se agota, los servicios se detienen.

**Si un taller real lo usara**, habría que sumar un servidor propio de base de datos y los mensajes de WhatsApp. A unos S/ 0.10 por mensaje (S44), un taller con 100 órdenes al mes y 4 avisos por orden pagaría cerca de S/ 40 al mes. Es un ejemplo de cálculo, no una medición.

## 6.6 Plan de sprints

Los objetivos y las stories de cada sprint están en la sección 3.8. Aquí se muestra cuándo sale cada versión. Los días son hábiles y se cuentan desde el inicio del Sprint 0, cuya fecha fija el autor.

| Días | Sprint | SP | Versión |
|---|---|---|---|
| 1–2 | Sprint 0 · Preparación | 17 | — |
| 3–4 | Sprint 1 · Talleres y acceso | 25 | — |
| 5–6 | Sprint 2 · Ingreso del equipo | 25 | — |
| 7–8 | Sprint 3 · Órdenes y seguimiento | 25 | **v0.1.0** |
| 9–10 | Sprint 4 · Presupuestos | 27 | — |
| 11–12 | Sprint 5 · Avisos | 24 | **v0.2.0** |
| 13–14 | Sprint 6 · Cierre de la orden y personal | 23 | — |
| 15–16 | Sprint 7 · Taller público y auditoría | 26 | **v0.3.0** |
| 17–18 | Sprint 8 · Portal del cliente | 22 | — |
| 19–20 | Sprint 9 · Landing y release | 20 | **v1.0.0** |
| | **Total** | **234** | |

*Tabla 6.9. Calendario de sprints y versiones.*

**Es una hipótesis exigente.** 25 story points en dos días es mucho para una persona, incluso con IA. Se mide la velocidad real en los Sprints 1 y 2, y en la retrospectiva del Sprint 2 se decide:

- Si se completan 20 SP o más por sprint, el plan sigue igual.
- Si se completan menos, los siete sprints restantes pasan a 3 días y el total sube de 20 a 27 días hábiles.
- La calidad no se negocia: se reduce el alcance, nunca la Definition of Done. Lo primero en salir es lo que menos afecta al flujo central: el portal del cliente (Sprint 8) y el modo oscuro.

| Riesgo | Señal | Respuesta |
|---|---|---|
| La IA produce más código del que se alcanza a revisar | Pull requests grandes o revisiones apuradas | Un pull request por story; no se empieza otra sin fusionar la anterior |
| Un servicio no está disponible en la suscripción | Error al crear el recurso | Se crea todo en el Sprint 0. La alternativa es West US 2 |
| El crédito se agota | Alerta del 50 % | Volver a F1 y apagar la base de datos |
| Meta demora la aprobación de las plantillas | Siguen «en revisión» en el Sprint 4 | Enviarlas en el Sprint 3; mientras tanto, solo correo |
| No se consigue un dominio | Sprint 7 sin dominio | Comprar uno o publicar v1.0.0 con la limitación de 6.4.7 |

*Tabla 6.10. Riesgos de la entrega.*

## 6.7 Sprint 0

**Objetivo:** un «hola mundo» de punta a punta, desplegado y verificado. Demuestra que la arquitectura, el pipeline y Azure funcionan juntos.

**Antes de empezar**, el autor prepara lo que ninguna story incluye:

- alertas de gasto y, desde el primer día, los recursos de Azure;
- protección de `main` y `develop` en los repositorios;
- `CLAUDE.md` en cada repositorio de código, con las reglas de los capítulos 5 y 6;
- cuenta de Gmail de FixTrack con verificación en dos pasos.

| Orden | Story | SP | Se demuestra con |
|---|---|---|---|
| 1 | TS13 · Esqueleto por capas | 3 | `GET /api/v1/health` responde 200 y la app muestra ese estado |
| 2 | TS14 · Integración continua | 3 | Un pull request con una prueba rota no se puede fusionar |
| 3 | NF13 · Calidad del código | 2 | El pipeline mide la cobertura, y las pruebas de arquitectura detectan un uso prohibido entre contexts |
| 4 | TS15 · Migraciones y semilla | 2 | Una base vacía queda lista con un comando, y pasan las pruebas de `diagrams/database/` |
| 5 | TS16 · Errores y logging | 2 | Un error devuelve Problem Details, sin detalles internos |
| 6 | TS06 · OpenAPI | 2 | La documentación se abre en la demo y no en producción |
| 7 | TS17 · Despliegue continuo | 3 | Una fusión a `develop` aparece en la demo sin pasos manuales |
| | **Total** | **17** | |

*Tabla 6.11. Stories del Sprint 0, en orden.*
