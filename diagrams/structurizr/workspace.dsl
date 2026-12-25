workspace "FixTrack" "Plataforma web para talleres de reparación de celulares y laptops" {

    !identifiers hierarchical

    model {
        properties {
            "structurizr.groupSeparator" "/"
        }

        visitor  = person "Visitante" "Conoce el producto en la landing."
        customer = person "Cliente" "Sigue su reparación y responde el presupuesto. Tener cuenta es opcional."
        staff    = person "Personal del taller" "Dueño, recepcionista y técnico. Cada uno con los permisos de su rol."

        whatsapp = softwareSystem "WhatsApp Cloud API" "Servicio de Meta que entrega los avisos por WhatsApp." "External"
        email    = softwareSystem "Proveedor de correo" "Entrega los correos: avisos, enlaces y verificación." "External"

        breached = softwareSystem "Pwned Passwords" "Servicio público que indica si una contraseña aparece en filtraciones. Solo recibe 5 caracteres de su huella." "External"

        fixtrack = softwareSystem "FixTrack" "Registra las reparaciones, permite seguirlas en línea y aprobar presupuestos." {

            landing = container "Landing page" "Presenta el producto y dirige al registro, al seguimiento o al ingreso." "HTML, CSS, JavaScript, GSAP" "Web"
            web     = container "Aplicación web" "Pantallas del personal, seguimiento público, aprobación y «Mis reparaciones»." "Vue 3, Vite, PrimeVue, Pinia" "Web"

            api = container "API" "Reglas del negocio y trabajos programados. Un solo despliegue dividido en módulos, uno por bounded context." "ASP.NET Core, EF Core" "Api" {

                group "Núcleo" {
                    repairOrders = component "Repair Orders" "Cliente, equipo, orden, diagnóstico, historial, entrega y garantía." "Módulo .NET" "Core"
                    quotes       = component "Quotes" "Presupuestos, versiones, enlace de aprobación y respuesta." "Módulo .NET" "Core"
                }
                group "Soporte" {
                    shops    = component "Shops" "Perfil, plazos y página pública del taller." "Módulo .NET" "Supporting"
                    tracking = component "Tracking" "Seguimiento público por código, sin datos personales." "Módulo .NET, solo lectura" "Supporting"
                    portal   = component "Customer Portal" "Cuenta del cliente y órdenes vinculadas." "Módulo .NET" "Supporting"
                }
                group "Genérico" {
                    iam           = component "IAM" "Ingreso, sesiones, personal, roles e invitaciones." "Módulo .NET" "Generic"
                    notifications = component "Notifications" "Bandeja de salida, plantillas, envíos y webhook." "Módulo .NET" "Generic"
                }
                group "Shared" {
                    pipeline = component "Request Pipeline" "Valida el token y su sesión, fija el taller de la petición y limita intentos." "Middleware de ASP.NET Core" "Shared"
                    jobs     = component "Scheduled Jobs" "Vence presupuestos, recuerda recojos, anonimiza y envía la bandeja." "Servicio en segundo plano" "Shared"
                    audit    = component "Audit Log" "Registro de solo inserción de las acciones importantes." "Servicio compartido" "Shared"
                }
            }

            db    = container "Base de datos" "Un esquema por bounded context, con seguridad por filas (RLS) por taller." "PostgreSQL 16" "Database"
            files = container "Almacén de archivos" "Fotos de ingreso, firmas y logos. Acceso con enlaces temporales." "Azure Blob Storage" "Files"
        }

        # System context
        visitor  -> fixtrack "Conoce el producto"
        customer -> fixtrack "Sigue su reparación y responde el presupuesto"
        staff    -> fixtrack "Registra órdenes, presupuestos y entregas"
        fixtrack -> email    "Envía correos"
        fixtrack -> whatsapp "Envía avisos"
        fixtrack -> breached "Consulta contraseñas filtradas"
        email    -> customer "Entrega el correo"
        whatsapp -> customer "Entrega el aviso"

        # Containers
        visitor  -> fixtrack.landing "Visita" "HTTPS"
        customer -> fixtrack.web "Consulta y aprueba" "HTTPS"
        staff    -> fixtrack.web "Gestiona el taller" "HTTPS"
        fixtrack.landing -> fixtrack.web "Dirige a registro, seguimiento o ingreso" "Enlace"

        fixtrack.web -> fixtrack.api "Hace peticiones" "JSON/HTTPS"
        fixtrack.api -> fixtrack.db "Lee y guarda" "EF Core"
        fixtrack.api -> fixtrack.files "Guarda fotos, firmas y logos" "HTTPS"
        fixtrack.api -> email "Envía correos" "SMTP o HTTPS" "Far"
        fixtrack.api -> whatsapp "Envía plantillas" "HTTPS" "Far"
        fixtrack.api -> breached "Consulta contraseñas filtradas" "HTTPS"
        whatsapp -> fixtrack.api "Informa entregas y «STOP»" "Webhook firmado" "Back"

        # Components
        fixtrack.web -> fixtrack.api.pipeline "Hace peticiones" "JSON/HTTPS"
        whatsapp     -> fixtrack.api.notifications "Informa entregas y «STOP»" "Webhook firmado" "Back"

        fixtrack.api.pipeline -> fixtrack.api.repairOrders "Dirige la petición"
        fixtrack.api.pipeline -> fixtrack.api.quotes "Dirige la petición"
        fixtrack.api.pipeline -> fixtrack.api.shops "Dirige la petición"
        fixtrack.api.pipeline -> fixtrack.api.tracking "Dirige la petición"
        fixtrack.api.pipeline -> fixtrack.api.portal "Dirige la petición"
        fixtrack.api.pipeline -> fixtrack.api.iam "Dirige la petición"
        fixtrack.api.pipeline -> fixtrack.api.audit "Consulta del dueño (US37)"

        fixtrack.api.quotes       -> fixtrack.api.repairOrders "Eventos del presupuesto" "Misma transacción" "Back"
        fixtrack.api.repairOrders -> fixtrack.api.quotes "Contacto corregido" "Misma transacción" "Far"
        fixtrack.api.repairOrders -> fixtrack.api.tracking "Eventos de la orden" "Evento interno"
        fixtrack.api.iam          -> fixtrack.api.repairOrders "Cuenta desactivada" "Evento interno" "Back"
        fixtrack.api.tracking     -> fixtrack.api.quotes "Lee el presupuesto" "Interfaz + ACL" "Back"
        fixtrack.api.tracking     -> fixtrack.api.shops "Lee el perfil público" "Interfaz + ACL"
        fixtrack.api.repairOrders -> fixtrack.api.iam "Valida al técnico" "Interfaz + ACL"
        fixtrack.api.repairOrders -> fixtrack.api.notifications "Deja avisos en la bandeja" "Misma transacción"
        fixtrack.api.quotes       -> fixtrack.api.notifications "Deja avisos en la bandeja" "Misma transacción"
        fixtrack.api.repairOrders -> fixtrack.api.shops "Lee los plazos" "Interfaz + ACL"
        fixtrack.api.quotes       -> fixtrack.api.shops "Lee los plazos" "Interfaz + ACL" "Far"
        fixtrack.api.shops        -> fixtrack.api.iam "Crea la cuenta del dueño" "Interfaz + ACL" "Far"
        fixtrack.api.portal       -> fixtrack.api.tracking "Lee las órdenes vinculadas" "Interfaz + ACL"
        fixtrack.api.portal       -> fixtrack.api.iam "Crea la cuenta del cliente" "Interfaz + ACL"
        fixtrack.api.portal       -> fixtrack.api.notifications "Pide enviar verificaciones" "Interfaz"
        fixtrack.api.iam          -> fixtrack.api.notifications "Pide enviar el restablecimiento" "Interfaz"

        fixtrack.api.notifications -> fixtrack.api.repairOrders "Informa envíos y «STOP»" "Evento interno" "Back"
        fixtrack.api.portal       -> fixtrack.api.repairOrders "Busca órdenes por correo verificado" "Interfaz + ACL"

        fixtrack.api.jobs -> fixtrack.api.quotes "Vence presupuestos"
        fixtrack.api.jobs -> fixtrack.api.repairOrders "Recuerda recojos, vence códigos y anonimiza"
        fixtrack.api.jobs -> fixtrack.api.notifications "Envía la bandeja"
        fixtrack.api.repairOrders -> fixtrack.api.audit "Estados, código y datos del cliente"
        fixtrack.api.quotes       -> fixtrack.api.audit "Presupuestos y respuestas"
        fixtrack.api.iam          -> fixtrack.api.audit "Permisos del personal"
        fixtrack.api.notifications -> fixtrack.api.audit "Avisos enviados y fallidos"
        fixtrack.api.iam          -> breached "Consulta contraseñas filtradas" "HTTPS"

        fixtrack.api.repairOrders  -> fixtrack.db "Esquema repair_orders" "EF Core"
        fixtrack.api.quotes        -> fixtrack.db "Esquema quotes" "EF Core"
        fixtrack.api.shops         -> fixtrack.db "Esquema shops" "EF Core"
        fixtrack.api.tracking      -> fixtrack.db "Esquema tracking" "EF Core"
        fixtrack.api.portal        -> fixtrack.db "Esquema customer_portal" "EF Core"
        fixtrack.api.iam           -> fixtrack.db "Esquema iam" "EF Core"
        fixtrack.api.notifications -> fixtrack.db "Esquema notifications" "EF Core"
        fixtrack.api.audit         -> fixtrack.db "Esquema audit" "EF Core"
        fixtrack.api.repairOrders  -> fixtrack.files "Fotos de ingreso" "HTTPS"
        fixtrack.api.quotes        -> fixtrack.files "Firmas" "HTTPS"
        fixtrack.api.shops         -> fixtrack.files "Logos" "HTTPS"
        fixtrack.api.notifications -> email "Envía correos" "SMTP o HTTPS" "Far"
        fixtrack.api.notifications -> whatsapp "Envía plantillas" "HTTPS" "Far"

        production = deploymentEnvironment "Producción" {
            device = deploymentNode "Dispositivo del usuario" "" "Celular o computadora" {
                browser = deploymentNode "Navegador web" "" "Chrome, Edge, Firefox o Safari" {
                    webInst     = containerInstance fixtrack.web
                    landingInst = containerInstance fixtrack.landing
                }
            }
            azure = deploymentNode "Microsoft Azure" "" "Suscripción Azure for Students" "Azure" {
                swa = deploymentNode "Static Web Apps" "Entrega los archivos de la landing y de la aplicación." "Plan Free, West US 2" {
                    static = infrastructureNode "Archivos estáticos" "Dos sitios con certificado TLS." "HTML, CSS, JavaScript"
                }
                app = deploymentNode "App Service" "" "Linux, .NET 10, Chile Central" {
                    apiInst = containerInstance fixtrack.api
                }
                pg = deploymentNode "Azure PostgreSQL" "" "Flexible Server, Chile Central" {
                    dbInst = containerInstance fixtrack.db
                }
                st = deploymentNode "Storage Account" "" "Blob Storage, Chile Central" {
                    containerInstance fixtrack.files
                }
                bk = deploymentNode "Respaldos" "" "Storage Account, West US 2" {
                    backup = infrastructureNode "Copia diaria" "Copia cifrada de las 03:00 (NF06)." "pg_dump"
                }
                vault    = infrastructureNode "Key Vault" "Claves del JWT, de la base de datos y de los proveedores." "Azure Key Vault"
                insights = infrastructureNode "Monitoreo" "Logs sin datos personales y alertas (NF12)." "Application Insights"
            }
            ext = deploymentNode "Servicios externos" "" "Internet" {
                softwareSystemInstance email
                softwareSystemInstance whatsapp
                softwareSystemInstance breached
            }
            azure.app.apiInst -> azure.vault "Lee secretos" "Identidad administrada"
            azure.app.apiInst -> azure.insights "Envía logs" "HTTPS"
            azure.pg.dbInst -> azure.bk.backup "Se copia cada día" "pg_dump"
            azure.swa.static -> device.browser.webInst "Entrega" "HTTPS"
            azure.swa.static -> device.browser.landingInst "Entrega" "HTTPS"
        }
    }

    views {
        properties {
            "structurizr.locale" "es-PE"
            "structurizr.timestamp" "false"
            "structurizr.sort" "key"
        }

        systemContext fixtrack "C4-1-Contexto" {
            title "FixTrack · Nivel 1: contexto del sistema"
            include *
            autolayout tb 280 440
        }
        container fixtrack "C4-2-Contenedores" {
            title "FixTrack · Nivel 2: contenedores"
            include *
            autolayout tb 280 260
        }
        component fixtrack.api "C4-3a-Componentes-Negocio" {
            title "FixTrack · Nivel 3: cómo se comunican los módulos del API"
            include element.parent==fixtrack.api
            exclude fixtrack.api.pipeline fixtrack.api.jobs fixtrack.api.audit fixtrack.api.notifications breached
            autolayout tb 370 460
        }
        component fixtrack.api "C4-3b-Componentes-Avisos" {
            title "FixTrack · Nivel 3: quién genera los avisos y cómo salen"
            include fixtrack.api.quotes fixtrack.api.repairOrders fixtrack.api.portal fixtrack.api.iam fixtrack.api.notifications fixtrack.api.jobs
            include email whatsapp
            exclude relationship==*
            include relationship.destination==fixtrack.api.notifications
            include fixtrack.api.notifications->email fixtrack.api.notifications->whatsapp fixtrack.api.notifications->fixtrack.api.repairOrders
            autolayout lr 500 120
        }
        component fixtrack.api "C4-3c-Componentes-Entradas" {
            title "FixTrack · Nivel 3: peticiones y trabajos programados"
            include element.parent==fixtrack.api
            include fixtrack.web
            exclude fixtrack.api.audit
            exclude relationship==*
            include relationship.source==fixtrack.web
            include relationship.source==fixtrack.api.pipeline
            include relationship.source==fixtrack.api.jobs
            autolayout lr 430 80
        }
        component fixtrack.api "C4-3d-Componentes-Datos" {
            title "FixTrack · Nivel 3: cada módulo guarda en su propio esquema"
            include element.parent==fixtrack.api
            include fixtrack.db
            exclude fixtrack.api.pipeline fixtrack.api.jobs
            exclude relationship==*
            include relationship.destination==fixtrack.db
            autolayout lr 420 90
        }
        component fixtrack.api "C4-3e-Componentes-Auditoria" {
            title "FixTrack · Nivel 3: qué queda en la auditoría y quién la consulta"
            include fixtrack.web fixtrack.api.pipeline fixtrack.api.quotes fixtrack.api.repairOrders fixtrack.api.iam fixtrack.api.notifications fixtrack.api.audit fixtrack.db
            exclude relationship==*
            include relationship.destination==fixtrack.api.audit
            include fixtrack.web->fixtrack.api.pipeline fixtrack.api.audit->fixtrack.db
            autolayout lr 440 90
        }
        dynamic fixtrack.api "C4-4-Aprobar-presupuesto" {
            title "FixTrack · Vista dinámica: el cliente aprueba un presupuesto (US14, TS04)"
            fixtrack.web -> fixtrack.api.pipeline "El cliente aprueba: envía la decisión con el token del enlace"
            fixtrack.api.pipeline -> fixtrack.api.quotes "Limita intentos y pasa la petición"
            fixtrack.api.quotes -> fixtrack.db "Abre la transacción y guarda la respuesta"
            fixtrack.api.quotes -> fixtrack.api.repairOrders "QuoteApproved"
            fixtrack.api.repairOrders -> fixtrack.api.tracking "RepairStarted: actualiza el seguimiento"
            fixtrack.api.repairOrders -> fixtrack.api.notifications "Deja el aviso en la bandeja"
            fixtrack.api.quotes -> fixtrack.api.audit "Registra versión, total y canal; confirma todo junto"
            fixtrack.api.jobs -> fixtrack.api.notifications "Después, envía el aviso por WhatsApp"
            autolayout lr 480 200
        }
        deployment fixtrack production "C4-5a-Despliegue-Acceso" {
            title "FixTrack · Despliegue en producción (1 de 2): usuarios y servicios externos"
            include *
            exclude production.azure.pg production.azure.st production.azure.bk production.azure.vault production.azure.insights
            autolayout tb 420 440
        }
        deployment fixtrack production "C4-5b-Despliegue-Datos" {
            title "FixTrack · Despliegue en producción (2 de 2): datos, secretos y monitoreo"
            include *
            exclude production.device production.ext production.azure.swa
            autolayout lr 420 110
        }

        styles {
            element "Element" {
                color #ffffff
                stroke #004D43
                strokeWidth 2
                fontSize 32
                width 520
                height 340
                shape RoundedBox
            }
            element "Person" {
                background #0E1513
                shape Person
            }
            element "Software System" {
                background #006B5F
            }
            element "External" {
                background #64748B
                stroke #475569
            }
            element "Container" {
                background #006B5F
            }
            element "Web" {
                shape WebBrowser
            }
            element "Database" {
                shape Cylinder
            }
            element "Files" {
                shape Folder
            }
            element "Component" {
                background #006B5F
            }
            element "Supporting" {
                background #B45309
                stroke #7C3A06
            }
            element "Generic" {
                background #475569
                stroke #334155
            }
            element "Shared" {
                background #6D28D9
                stroke #4C1D95
            }
            element "Infrastructure Node" {
                background #ffffff
                color #0E1513
            }
            element "Deployment Node" {
                color #0E1513
                stroke #64748B
            }
            element "Group" {
                color #334155
                fontSize 32
            }
            relationship "Relationship" {
                color #334155
                thickness 2
                fontSize 30
                style solid
                width 330
            }
            relationship "Back" {
                position 28
            }
            relationship "Far" {
                position 72
            }
        }
    }
}
