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

> Pendiente. Se completa en la rama `feature/chapter-06-implementation`.

## 6.5 Costos

> Pendiente. Se completa en la rama `feature/chapter-06-implementation`.

## 6.6 Plan de sprints

> Pendiente. Se completa en la rama `feature/chapter-06-implementation`.

## 6.7 Sprint 0

> Pendiente. Se completa en la rama `feature/chapter-06-implementation`.
