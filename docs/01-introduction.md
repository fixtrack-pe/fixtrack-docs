# Capítulo 1. Introducción

## 1.1 Resumen del proyecto

FixTrack es una plataforma web multi-taller para talleres de reparación de celulares y laptops. Cada taller tiene su espacio aislado y su página pública; el taller registra cada orden con el estado de ingreso del equipo, el técnico actualiza su avance y el cliente la sigue con un código, un QR o su cuenta opcional, aprueba presupuestos con constancia y recibe avisos por correo y WhatsApp.

El informe se concentra en **la estructura del producto, el código y Scrum**. La investigación documental quedó cerrada; su resumen está en la sección 1.2 y en el capítulo 2.

### 1.1.1 Cifras de la especificación

| Tipo                        | Cantidad | Story points |
|-----------------------------|----------|--------------|
| User stories funcionales    | 41       | 114          |
| User stories no funcionales | 14       | 30           |
| Technical stories           | 20       | 59           |
| Evil user stories           | 13       | 31           |
| Total                       | 88       | 234          |

Las **user stories funcionales** describen *qué hace* el sistema para un usuario; las **user stories no funcionales** describen *cómo debe comportarse* (seguridad, rendimiento, privacidad) y se escriben con el mismo patrón para que sean verificables.

## 1.2 Problemática

El detalle y las fuentes de esta sección están en la investigación documental del proyecto, que queda cerrada.

### 1.2.1 Enunciado del problema

Los talleres pequeños de reparación de celulares y laptops de Lima no tienen una forma ordenada de registrar sus órdenes ni de informar el avance al cliente. El cliente no sabe en qué estado está su equipo y, sobre todo, no puede verificar qué piezas se usan ni qué aprobó. Esto genera llamadas constantes, técnicos interrumpidos, reclamos sin constancia y desconfianza hacia el taller \[C1, C3, C4\]. Las herramientas que ya lo resuelven están en inglés y cuestan desde 99 USD al mes \[S21\].

### 1.2.2 Análisis 5W2H

![Rueda 5W2H: el problema al centro y las siete preguntas alrededor](../assets/images/fig-01-5w2h.png)

*Figura 1. Análisis 5W2H de la problemática.*

La tabla siguiente amplía cada respuesta y cita sus fuentes.

| Pregunta | Respuesta                                                                                                                               |
|----------|-----------------------------------------------------------------------------------------------------------------------------------------|
| Qué      | El cliente no conoce el estado de su equipo y desconfía del presupuesto y de las piezas \[C1, C3\].                                     |
| Quién    | Talleres pequeños de celulares y laptops de Lima (1 a 5 personas) y sus clientes; el 99.2 % de hogares limeños tiene smartphone \[S3\]. |
| Dónde    | Galerías como Las Malvinas, Wilson y Paruro, en el Centro de Lima \[S4, S14, S15\], y talleres de barrio.                               |
| Cuándo   | Mientras el equipo está en el taller; el diagnóstico puede tomar hasta 7 días hábiles \[S8\].                                           |
| Por qué  | Registros en papel, presupuestos sin constancia y ningún canal de seguimiento \[S19, C4\].                                              |
| Cómo     | El cliente llama o va al taller; el técnico deja de reparar para responder \[S15\].                                                     |
| Cuánto   | Sin cifras públicas: se medirá con las métricas M1–M6.                                                                                  |

### 1.2.3 Métricas de éxito

Línea base: piloto de 4 semanas con un taller. Hasta tenerla, las metas son provisionales.

| ID  | Métrica                              | Cómo se mide                                         | Meta                  |
|-----|--------------------------------------|------------------------------------------------------|-----------------------|
| M1  | Consultas de seguimiento por orden   | Evento registrado por la app, mensual                | Referencia para M5    |
| M2  | Tiempo de respuesta al presupuesto   | Mediana de horas entre envío y respuesta             | \< 24 h (provisional) |
| M3  | Presupuestos respondidos sin llamada | Respuestas por enlace o presenciales ÷ enviados      | ≥ 70 % (provisional)  |
| M4  | Tiempo de ciclo de la orden          | Mediana de días de «Recibido» a «Listo para recoger» | Con línea base        |
| M5  | Llamadas de seguimiento por orden    | Hoja de conteo 2 semanas antes y 2 después           | Con línea base        |
| M6  | Equipos abandonados                  | «Abandonado» ÷ órdenes cerradas, trimestral          | Con línea base        |

El diagrama de Ishikawa y las hipótesis por validar están en el capítulo 2 (secciones 2.2 y 2.6).

## 1.3 Decisiones del proyecto

| Tema                | Decisión                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Modelo de producto  | **Multi-tenant** (aprobado por el autor el 14/12/2026): cada taller es un tenant con datos aislados y página pública `fixtrack.pe/{slug}`. El cliente consulta sin cuenta (código o QR) o con una cuenta global opcional, «Mis reparaciones».                                                                                                                                                                                                                                                                          |
| Presupuesto vencido | Cada presupuesto tiene una **vigencia**: el plazo que tiene el cliente para aprobarlo o rechazarlo (7 días por defecto, configurable por el taller). Si ese plazo termina sin respuesta, el presupuesto pasa al estado «Vencido» y ya no se puede aprobar con su enlace; la orden sigue en «Esperando aprobación». El técnico decide: emite una nueva versión con vigencia completa (US29) o envía la orden a «Por devolver». *Revisable.*                                                                             |
| WhatsApp            | Entra al MVP con la API oficial (WhatsApp Cloud API) y plantillas de utilidad, solo para clientes que lo aceptan. El código para vincular una orden (US36) usa una plantilla de autenticación, la única categoría que Meta permite para códigos de un solo uso \[S72\]. Todos los talleres comparten el número de FixTrack, así que el mensaje sale con ese nombre y menciona al taller en el texto. Meta cobra por mensaje entregado desde el 1/7/2025 y, desde el 1/10/2026, también cobra las plantillas de utilidad dentro de la ventana de 24 h \[S40\]. En Perú una plantilla de utilidad cuesta alrededor de S/ 0.10 \[S44\]. En desarrollo se usa el número de prueba de Meta, que permite enviar mensajes gratis a hasta 5 números verificados \[S47\]: el MVP se prueba sin pagar. *Revisable.* |
| Despliegue          | **Todo en Azure** con Azure for Students (sin tarjeta, 100 USD de crédito renovable cada año mientras se es estudiante) \[S48\]: API en App Service, base de datos en Azure Database for PostgreSQL, fotos en Blob Storage, y landing y app web en **Azure Static Web Apps (plan Free)** \[S49\]. El API y los datos están en la región Chile Central. El correo sale por Gmail SMTP hasta tener un dominio propio. Detalle y costos en las secciones 6.4 y 6.5.                                                                                                                                                                                       |
| Duración del sprint | **2 días hábiles** (sección 1.4.4). *Revisable tras el Sprint 2.*                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| Orden del backlog   | Por **núcleo**: primero lo que el resto necesita (esqueleto, taller, acceso, aislamiento), luego el flujo central (orden → seguimiento → presupuesto → avisos) y al final lo complementario (portal del cliente, landing). La seguridad entra junto con la funcionalidad que protege, no al final.                                                                                                                                                                                                                     |
| Nivel de seguridad  | Meta: **OWASP ASVS 5.0 nivel 2**, el nivel pensado para aplicaciones que manejan datos personales. Cada release se verifica contra esa lista (NF11). Los requisitos que no se cumplen en esta entrega se documentan como riesgo aceptado (sección 5.11). |
| Desarrollo          | Hecho por el autor **con asistencia de IA** (sección 1.4.5).                                                                                                                                                                                                                                                                                                                                                                                                                                                             |

## 1.4 Configuración del proyecto

### 1.4.1 Repositorios

Organización de GitHub **fixtrack-pe**. Repositorios públicos, licencia MIT, rama por defecto `develop` (GitFlow).

| Repositorio       | Contenido                                      | Tecnología                             | Idioma  |
|-------------------|------------------------------------------------|----------------------------------------|---------|
| fixtrack-landing  | Landing page                                   | HTML, CSS, JavaScript, GSAP            | Inglés  |
| fixtrack-frontend | Aplicación web (personal del taller y cliente) | Vue 3, Vite, PrimeVue, Pinia, vue-i18n | Inglés  |
| fixtrack-api      | RESTful API y trabajos en segundo plano        | ASP.NET Core, EF Core, PostgreSQL      | Inglés  |
| fixtrack-docs     | Este informe, ADR y diagramas                  | Markdown, PDF                          | Español |

### 1.4.2 Proyecto en Jira

Sitio `fixtrack.atlassian.net`, proyecto Scrum **FixTrack** con clave **FT** (los tickets se numeran FT-1, FT-2…). El ID del informe (US, NF, TS, ES) va al inicio del título de cada ticket. Etiquetas: `landing`, `frontend`, `api`, `technical`, `security`, `nfr`, `ai-assisted`.

| ID   | Épica                    | Qué agrupa                                                                         | Stories | SP  |
|------|--------------------------|------------------------------------------------------------------------------------|---------|-----|
| EP01 | Landing Page             | Secciones e información para visitantes                                            | 4       | 7   |
| EP02 | Repair Order Management  | Clientes, equipos, estado de ingreso, órdenes y estados                            | 13      | 40  |
| EP03 | Quotes & Approvals       | Diagnóstico, presupuestos, tipo de repuesto y aprobación con constancia            | 10      | 31  |
| EP04 | Tracking & Notifications | Seguimiento con código y QR, avisos por correo y WhatsApp, plazos de recojo        | 10      | 30  |
| EP05 | Shops & Access           | Taller (tenant), página pública, configuración, personal, inicio de sesión y roles | 13      | 36  |
| EP06 | Security                 | Evil user stories: abusos que el sistema debe impedir                              | 14      | 33  |
| EP07 | Customer Portal          | Cuenta opcional del cliente y sus órdenes en todos los talleres                    | 4       | 12  |
| EP08 | Platform & Quality       | Arquitectura, CI/CD, datos y requisitos no funcionales                             | 20      | 45  |

### 1.4.3 Scrum para un proyecto individual

Scrum está pensado para equipos. Aquí una sola persona asume los tres roles: **Product Owner** (define y ordena el backlog), **Scrum Master** (cuida que el proceso se cumpla) y **Developer**. La IA es una herramienta del Developer, no un miembro del equipo: no toma decisiones de producto ni aprueba su propio trabajo.

| Evento               | Timebox (sprint de 2 días)     | Cómo se aplica                                                                                                               |
|----------------------|--------------------------------|------------------------------------------------------------------------------------------------------------------------------|
| Sprint planning      | 30 min, inicio del día 1       | Se responde por qué (sprint goal), qué (stories del tope del backlog) y cómo (tareas en Jira). Se registra en fixtrack-docs. |
| Daily scrum          | 5 min al inicio de cada sesión | No hay con quién sincronizar: se reemplaza por revisar y actualizar el tablero de Jira y anotar bloqueos.                    |
| Sprint review        | 30 min, final del día 2        | Se despliega el incremento, se graba una demo corta (GIF o video) y, cuando es posible, se muestra a un usuario potencial.   |
| Sprint retrospective | 15 min, después de la review   | Qué funcionó, qué no y qué se cambia. Incluye una pregunta fija: ¿qué hizo mal la IA y cómo se evita la próxima vez?         |
| Backlog refinement   | 20 min, día 2                  | Se revisan criterios y story points de las stories del siguiente sprint.                                                     |

**Artefactos y compromisos:** product backlog → *product goal*: «Que cualquier taller pequeño de Lima registre sus órdenes y que sus clientes sigan y aprueben su reparación sin llamar»; sprint backlog → *sprint goal*; incremento → *Definition of Done* (sección 6.2). Cada release lleva su etiqueta `v0.x.0`.

### 1.4.4 Duración del sprint

La Guía Scrum solo fija un máximo de un mes; no hay mínimo, y algunos equipos usan sprints de un día \[S41\]. La regla útil es que el sprint dure lo justo para entregar un incremento terminado, y que la duración sea constante \[S41\].

| Opción               | A favor                                                                                                                                         | En contra                                                                                                                                                                                       |
|----------------------|-------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| 1 día                | Máximo ritmo de feedback.                                                                                                                       | Planning, review y retro consumen 1–1.5 h de cada día; no queda margen para revisar el código de la IA ni para refinar; los incrementos son demasiado pequeños para desplegar algo con sentido. |
| **2 días (elegido)** | Un incremento desplegable por sprint (≈ 25 SP con ayuda de IA); los eventos ocupan ≈ 1.5 h de 2 días; da tiempo para revisión humana y pruebas. | Exige stories pequeñas y bien refinadas (ninguna mayor a 5 SP).                                                                                                                                 |
| 3 días               | Más holgura por sprint.                                                                                                                         | Feedback más lento; con IA el trabajo de 3 días suele caber en 2.                                                                                                                               |



**Capacidad:** hipótesis inicial de **25 SP por sprint**. Se mide la velocidad real en los Sprints 1 y 2 y se ajusta el plan en la retrospectiva del Sprint 2. Total: 10 sprints (Sprint 0 + 9) ≈ 20 días hábiles.

### 1.4.5 Desarrollo asistido por IA

El autor desarrolla FixTrack con la asistencia de una IA para programar (Claude Code), para avanzar más rápido. El autor es responsable de todo el código: la IA propone y el autor revisa, entiende, corrige y aprueba.

#### Flujo por story

1.  **Refinar:** el autor revisa que la story cumpla la Definition of Ready.
2.  **Pruebas primero:** la IA convierte cada escenario «Dado que / cuando / entonces» en pruebas automatizadas que fallan.
3.  **Implementar:** la IA implementa siguiendo el `CLAUDE.md` del repo (arquitectura, convenciones, reglas de seguridad).
4.  **Revisar:** el autor lee todo el diff. El código sensible (autenticación, filtro por taller, tokens, subida de archivos, auditoría) se revisa línea por línea con la lista de control de seguridad.
5.  **CI:** el pull request pasa los mismos controles que el código escrito a mano (NF13).
6.  **Fusionar:** el autor hace cada commit tras revisar el cambio. El uso de IA se declara en este informe, en el README de cada repositorio y con la etiqueta `ai-assisted` en Jira.

#### Reglas

- **Nunca** se pasan a la IA secretos, claves, tokens ni datos reales de clientes; solo datos ficticios.
- **Toda dependencia nueva se verifica** (existe, está mantenida, tiene licencia compatible y no tiene vulnerabilidades conocidas) antes de instalarla. Los asistentes pueden sugerir paquetes que no existen y que un atacante podría registrar con ese nombre. Esto corresponde a la categoría A03:2025 de OWASP, fallas de la cadena de suministro de software \[S34\].
- **Investigación normativa con fuentes:** la IA investiga normas (OWASP, NIST, leyes peruanas) y siempre entrega la fuente primaria; el autor la verifica antes de convertirla en requisito.
- **Decisiones en ADR:** cada decisión de arquitectura queda en un Architecture Decision Record (un documento corto que registra el contexto, la decisión y sus consecuencias), aunque la haya sugerido la IA.
- **Medición:** se registra por sprint cuántos defectos encontró la revisión humana en el código generado, para mejorar el `CLAUDE.md`.
