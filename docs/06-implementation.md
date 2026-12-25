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

> Pendiente. Se completa en la rama `feature/chapter-06-implementation`.

## 6.3 GitFlow y convenciones

> Pendiente. Se completa en la rama `feature/chapter-06-implementation`.

## 6.4 Despliegue en Azure

> Pendiente. Se completa en la rama `feature/chapter-06-implementation`.

## 6.5 Costos

> Pendiente. Se completa en la rama `feature/chapter-06-implementation`.

## 6.6 Plan de sprints

> Pendiente. Se completa en la rama `feature/chapter-06-implementation`.

## 6.7 Sprint 0

> Pendiente. Se completa en la rama `feature/chapter-06-implementation`.
