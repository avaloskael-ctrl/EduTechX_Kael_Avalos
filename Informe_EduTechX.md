# Proyecto EduTechX — Informe Técnico y Evidencias

- **Organización:** TechSolutions
- **Plataforma:** EduTechX (Plataforma de e-learning interactiva y personalizada)
- **Responsable / Líder de equipo:** Kael Avalos
- **Repositorio:** `EduTechX_Kael_Avalos`
- **Rama de trabajo (script SQL):** `ET_MIB`

---

## 1. Importancia de los casos de uso en la especificación de requerimientos de "EduTechX"

Los **casos de uso** constituyen una técnica fundamental dentro de la ingeniería de requerimientos porque describen, de forma estructurada y comprensible, **cómo los distintos actores interactúan con el sistema para lograr un objetivo concreto**. En una plataforma de e-learning como **EduTechX**, que involucra múltiples roles y procesos académicos, su importancia se refleja en los siguientes puntos:

1. **Lenguaje común entre áreas:** Actúan como un puente entre el analista, los ingenieros de software, los especialistas de QA, el área de operaciones y los interesados del negocio (stakeholders), evitando malentendidos técnicos desde las etapas iniciales.
2. **Definición clara del alcance funcional:** Delimitan con precisión qué debe hacer la plataforma (acceso a cursos, evaluaciones, foros/mensajería, seguimiento de progreso) y qué queda fuera del alcance, reduciendo el riesgo de *scope creep* (crecimiento descontrolado del alcance).
3. **Identificación de flujos alternativos y de excepción:** No solo describen el "camino feliz", sino también escenarios críticos de negocio, como la pérdida de conexión durante una evaluación en línea, intentos agotados, cursos sin cupo o accesos denegados por rol.
4. **Base directa para QA y pruebas de aceptación:** Cada caso de uso se traduce de manera trazable en escenarios de prueba funcionales, criterios de aceptación y validaciones de regresión que el equipo de QA automatizará posteriormente.
5. **Reducción de costos de retrabajo:** Detectar omisiones o contradicciones durante la especificación de casos de uso resulta significativamente más económico que corregirlas cuando el sistema ya está codificado o en producción.

### ¿Cómo ayudan a comprender las necesidades de los usuarios?

- **Enfoque centrado en el usuario y sus metas:** Obligan al equipo a analizar la plataforma desde la perspectiva de cada actor (estudiante, instructor, administrador) en lugar de partir de decisiones puramente técnicas.
- **Comprensión de la personalización:** Al mapear el recorrido de un estudiante (inscripción, avance por módulos, resultados de evaluaciones y recomendaciones), el equipo identifica qué datos se necesitan para personalizar su ruta de aprendizaje.
- **Visibilidad de la interacción social y académica:** Aclaran cómo deben fluir las comunicaciones entre estudiantes e instructores (consultas, retroalimentación de evaluaciones, foros colaborativos) para garantizar una experiencia interactiva real.

### Ejemplos de casos de uso clave para EduTechX

| ID | Caso de uso | Actor principal | Objetivo del usuario |
| :--- | :--- | :--- | :--- |
| **CU-01** | Acceder a curso y ruta personalizada | Estudiante | Consultar contenidos del curso adaptados a su nivel y ritmo de avance. |
| **CU-02** | Realizar evaluación en línea | Estudiante | Responder cuestionarios o exámenes con control de tiempo y recibir retroalimentación. |
| **CU-03** | Interactuar en foros y mensajería | Estudiante / Instructor | Resolver dudas, debatir con compañeros y recibir guía del docente. |
| **CU-04** | Consultar seguimiento de progreso académico | Estudiante / Instructor | Visualizar porcentajes de avance, calificaciones e indicadores de desempeño. |
| **CU-05** | Gestionar cursos y evaluaciones | Instructor | Crear módulos, publicar material multimedia y configurar rúbricas o exámenes. |

---

## 2. Metodología de desarrollo recomendada y justificación

Para el proyecto **EduTechX** en **TechSolutions**, se recomienda adoptar una **metodología ágil basada en Scrum integrada con prácticas y cultura DevOps (Agile + DevSecOps)**.

### Justificación de la elección

1. **Alineación con el trabajo conjunto de Desarrollo y Operaciones:** El enunciado señala explícitamente que desarrollo y operaciones trabajan de forma colaborativa. **DevOps** elimina la barrera tradicional entre ambos equipos mediante automatización de integraciones y despliegues (**CI/CD**), infraestructura como código (IaC), monitoreo continuo y responsabilidad compartida sobre la estabilidad en producción.
2. **Estructura ideal para un equipo multidisciplinario:** El equipo está compuesto por ingenieros de software, analista y especialistas de QA. **Scrum** organiza este talento en un equipo multifuncional que trabaja en iteraciones cortas (*Sprints* de 2 semanas), donde el analista refina el *Product Backlog* junto al negocio, desarrollo implementa incrementos funcionales y QA valida calidad de forma continua (*Shift-Left Testing*).
3. **Adaptabilidad frente a requerimientos evolutivos:** Una plataforma de e-learning "interactiva y personalizada" suele evolucionar conforme los estudiantes e instructores utilizan los módulos iniciales. Scrum permite liberar un **Producto Mínimo Viable (MVP)** temprano (por ejemplo, catálogo de cursos y acceso básico), recopilar retroalimentación en cada *Sprint Review* y ajustar prioridades sin frenar el proyecto.
4. **Calidad y seguridad integradas desde el inicio (DevSecOps):** La combinación de Scrum y DevOps permite incorporar pruebas automatizadas (unitarias, de integración, de carga) y controles de seguridad (análisis estático SAST, revisión de dependencias) dentro del propio *pipeline* de entrega antes de cada despliegue.
5. **Visibilidad y mitigación temprana de riesgos:** Las ceremonias de Scrum (*Daily Standup*, *Sprint Planning*, *Review* y *Retrospective*) junto con métricas operativas de DevOps (frecuencia de despliegue, tiempo de recuperación, tasa de fallos) permiten al líder de equipo detectar cuellos de botella de forma oportuna.

---

## 3. Script en PowerShell para mover archivos `.sql` a una ubicación remota segura

### Diseño y buenas prácticas aplicadas

El script [`scripts/Mover-ScriptsSQL.ps1`](scripts/Mover-ScriptsSQL.ps1) implementa los siguientes controles técnicos y de seguridad:

- **Filtrado estricto por extensión (`*.sql`):** Solo selecciona archivos `.sql`, dejando intactos otros archivos en el directorio de origen (comprobado con `notas_no_sql.txt`).
- **Transferencia segura con verificación de integridad SHA-256:** Antes de mover cada archivo, calcula su hash `SHA-256` en origen, realiza la copia hacia el destino remoto seguro, recalcula el hash `SHA-256` en destino y **únicamente si ambos hashes coinciden elimina el archivo original**. Esto evita corrupción o pérdida de scripts ante interrupciones de red.
- **Prevención de sobrescritura silenciosa:** Si ya existe un archivo con el mismo nombre en destino, agrega una marca de tiempo (`yyyyMMdd_HHmmss`) para conservar el historial.
- **Bitácora de auditoría:** Registra fecha, hora, nivel (`INFO`, `OK`, `WARN`, `ERROR`), usuario ejecutante y resultado en `logs/transferencia_sql.log`.
- **Flexibilidad para entornos productivos:** Para fines de prueba se simula la ubicación remota mediante la carpeta local `.\ubicacion_remota_segura`, pero el parámetro `-RutaDestinoRemoto` soporta directamente rutas de red UNC cifradas (`\\servidor-respaldo\sql_seguro` sobre SMB 3.0+) y puede extenderse con SFTP/SSH (`Posh-SSH`) o almacenamiento en la nube (Azure Blob / AWS S3).

### Código del script (`scripts/Mover-ScriptsSQL.ps1`)

```powershell
<#
.SYNOPSIS
    Mueve archivos de script de base de datos (.sql) hacia una ubicacion remota segura.
.DESCRIPTION
    Script desarrollado para el proyecto EduTechX (TechSolutions).
    Identifica archivos con extension .sql en un directorio de origen, calcula su hash SHA-256,
    los transfiere a una ubicacion remota segura (directorio local simulado o ruta UNC segura),
    verifica la integridad en destino antes de eliminar el origen y registra una bitacora de auditoria.
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $false)]
    [string]$RutaOrigen = "",

    [Parameter(Mandatory = $false)]
    [string]$RutaDestinoRemoto = "",

    [Parameter(Mandatory = $false)]
    [string]$RutaLog = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$directorioBase = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
    Split-Path -Parent $PSScriptRoot
}
else {
    (Get-Location).Path
}

if ([string]::IsNullOrWhiteSpace($RutaOrigen)) {
    $RutaOrigen = Join-Path $directorioBase "db_scripts"
}
if ([string]::IsNullOrWhiteSpace($RutaDestinoRemoto)) {
    $RutaDestinoRemoto = Join-Path $directorioBase "ubicacion_remota_segura"
}
if ([string]::IsNullOrWhiteSpace($RutaLog)) {
    $RutaLog = Join-Path $directorioBase "logs\transferencia_sql.log"
}

function Write-AuditLog {
    param(
        [string]$Nivel,
        [string]$Mensaje
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $linea = "[$timestamp] [$Nivel] [Usuario: $env:USERNAME] $Mensaje"
    Add-Content -Path $RutaLog -Value $linea -Encoding UTF8

    switch ($Nivel) {
        "INFO"  { Write-Host $linea -ForegroundColor Cyan }
        "OK"    { Write-Host $linea -ForegroundColor Green }
        "WARN"  { Write-Host $linea -ForegroundColor Yellow }
        "ERROR" { Write-Host $linea -ForegroundColor Red }
        default { Write-Host $linea }
    }
}

try {
    # 1. Preparar directorio de logs
    $dirLog = Split-Path -Parent $RutaLog
    if (-not (Test-Path -Path $dirLog)) {
        New-Item -ItemType Directory -Path $dirLog -Force | Out-Null
    }

    Write-AuditLog -Nivel "INFO" -Mensaje "=== Inicio de transferencia segura de scripts .sql (EduTechX) ==="
    Write-AuditLog -Nivel "INFO" -Mensaje "Origen: $RutaOrigen"
    Write-AuditLog -Nivel "INFO" -Mensaje "Destino remoto seguro: $RutaDestinoRemoto"

    # 2. Validar existencia del directorio de origen
    if (-not (Test-Path -Path $RutaOrigen -PathType Container)) {
        throw "El directorio de origen no existe: $RutaOrigen"
    }

    # 3. Verificar o crear la ubicacion remota segura
    if (-not (Test-Path -Path $RutaDestinoRemoto -PathType Container)) {
        New-Item -ItemType Directory -Path $RutaDestinoRemoto -Force | Out-Null
        Write-AuditLog -Nivel "INFO" -Mensaje "Directorio de destino creado correctamente."
    }

    # 4. Buscar unicamente archivos .sql
    $archivosSql = @(Get-ChildItem -Path $RutaOrigen -Filter "*.sql" -File)

    if ($archivosSql.Count -eq 0) {
        Write-AuditLog -Nivel "WARN" -Mensaje "No se encontraron archivos .sql en el directorio de origen."
        exit 0
    }

    Write-AuditLog -Nivel "INFO" -Mensaje "Se detectaron $($archivosSql.Count) archivo(s) .sql para transferir."

    $movidos = 0
    $fallidos = 0

    foreach ($archivo in $archivosSql) {
        $rutaArchivoDestino = Join-Path -Path $RutaDestinoRemoto -ChildPath $archivo.Name

        # Evitar sobrescritura silenciosa si ya existe un archivo con el mismo nombre
        if (Test-Path -Path $rutaArchivoDestino) {
            $selloTiempo = Get-Date -Format "yyyyMMdd_HHmmss"
            $nuevoNombre = "{0}_{1}{2}" -f $archivo.BaseName, $selloTiempo, $archivo.Extension
            $rutaArchivoDestino = Join-Path -Path $RutaDestinoRemoto -ChildPath $nuevoNombre
            Write-AuditLog -Nivel "WARN" -Mensaje "El archivo '$($archivo.Name)' ya existia en destino. Se guardara como '$nuevoNombre'."
        }

        if ($PSCmdlet.ShouldProcess($archivo.FullName, "Mover con verificacion SHA-256 hacia $rutaArchivoDestino")) {
            try {
                # Calcular hash SHA-256 en origen
                $hashOrigen = (Get-FileHash -Path $archivo.FullName -Algorithm SHA256).Hash

                # Copiar primero hacia destino remoto seguro
                Copy-Item -Path $archivo.FullName -Destination $rutaArchivoDestino -Force

                # Verificar integridad mediante hash SHA-256 en destino
                $hashDestino = (Get-FileHash -Path $rutaArchivoDestino -Algorithm SHA256).Hash

                if ($hashOrigen -eq $hashDestino) {
                    # Solo tras confirmar integridad, eliminar el archivo en origen
                    Remove-Item -Path $archivo.FullName -Force
                    $movidos++
                    Write-AuditLog -Nivel "OK" -Mensaje "Movido: $($archivo.Name) | SHA256 verificado: $($hashDestino.Substring(0, 16))..."
                }
                else {
                    Remove-Item -Path $rutaArchivoDestino -Force -ErrorAction SilentlyContinue
                    $fallidos++
                    Write-AuditLog -Nivel "ERROR" -Mensaje "Fallo de integridad SHA-256 en '$($archivo.Name)'. Se conservo el archivo original."
                }
            }
            catch {
                $fallidos++
                Write-AuditLog -Nivel "ERROR" -Mensaje "Error al mover '$($archivo.Name)': $($_.Exception.Message)"
            }
        }
    }

    Write-AuditLog -Nivel "INFO" -Mensaje "=== Resumen: $movidos archivo(s) movido(s), $fallidos error(es). ==="

    if ($fallidos -gt 0) {
        exit 1
    }
}
catch {
    Write-AuditLog -Nivel "ERROR" -Mensaje "Error critico durante la ejecucion: $($_.Exception.Message)"
    exit 1
}
```

### Evidencia de ejecución

![Ejecución de Mover-ScriptsSQL.ps1](evidencias/01_ejecucion_script_powershell.png)

Como se observa en la captura:
- Inicialmente `.\db_scripts` contenía 3 scripts `.sql` (`01_crear_tablas_edutechx.sql`, `02_datos_iniciales_cursos.sql`, `03_vista_progreso_academico.sql`) y 1 archivo de control no SQL (`notas_no_sql.txt`).
- Tras ejecutar `Mover-ScriptsSQL.ps1`, los 3 archivos `.sql` fueron transferidos a `.\ubicacion_remota_segura` con verificación `SHA-256` exitosa y `0` errores, mientras `notas_no_sql.txt` permaneció intacto en origen.

---

## 4. Características clave de un sistema de control de versiones (VCS) y creación del repositorio

### Características clave requeridas para "EduTechX"

Dado que el equipo combina desarrollo, QA y operaciones (DevOps), un sistema de control de versiones como **Git** (complementado con plataformas como GitHub, GitLab o Azure DevOps) debe ofrecer:

1. **Arquitectura distribuida:** Permite a cada integrante trabajar localmente con el historial completo, facilitando el desarrollo paralelo y la resiliencia ante caídas de red.
2. **Ramificación y fusión eficientes (*Branching & Merging*):** Indispensable para aislar nuevas funcionalidades (por ejemplo, la rama `ET_MIB`), correcciones urgentes (*hotfixes*) y versiones estables sin comprometer la rama principal (`main`).
3. **Trazabilidad y auditoría completa:** Cada cambio queda registrado con autor, fecha, descripción y diferencias exactas (*diff*), permitiendo realizar *rollbacks* rápidos ante errores en producción o en scripts de base de datos.
4. **Revisión de código y gobernanza (*Pull/Merge Requests* y ramas protegidas):** Asegura que ningún cambio llegue a producción sin revisión por pares y aprobaciones de calidad.
5. **Integración nativa con pipelines CI/CD:** Dispara automáticamente compilaciones, pruebas automatizadas (QA), escaneos de seguridad (SAST/detección de secretos) y despliegues controlados.
6. **Seguridad y control de acceso basado en roles (RBAC):** Restringe quién puede fusionar o desplegar en ramas productivas y admite firma criptográfica de commits (GPG/SSH).

### Proceso realizado: repositorio `EduTechX_Kael_Avalos` y rama `ET_MIB`

Se ejecutaron los siguientes pasos en el directorio independiente `C:\Users\avalo\OneDrive\Documents\EduTechX_Kael_Avalos`:

1. Inicialización del repositorio local con rama principal `main` (`git init -b main`).
2. Primer commit base con `.gitignore` y `README.md` (`127ac7a`).
3. Creación y cambio a la rama solicitada **`ET_MIB`** (`git checkout -b ET_MIB`).
4. Carga y confirmación del script de la pregunta N° 3 (`scripts/Mover-ScriptsSQL.ps1`) en la rama `ET_MIB` (`2f612e6`).
5. Verificación mediante `git branch -a`, `git log --oneline --graph --decorate --all` y `git show --stat ET_MIB`.

### Evidencia del proceso en Git

![Creación del repositorio EduTechX_Kael_Avalos y carga en rama ET_MIB](evidencias/02_git_repositorio_rama_ET_MIB.png)

### Comandos listos para subir el repositorio a GitHub

```powershell
# 1. Crear un repositorio vacío en GitHub llamado: EduTechX_Kael_Avalos
# 2. Vincular el remoto y subir ambas ramas desde la carpeta del proyecto:
cd "C:\Users\avalo\OneDrive\Documents\EduTechX_Kael_Avalos"
git remote add origin https://github.com/avaloskael-ctrl/EduTechX_Kael_Avalos.git
git push -u origin main
git push -u origin ET_MIB
```

---

## 5. Herramienta recomendada para pruebas automatizadas de carga

Para las pruebas automatizadas de carga y rendimiento de **EduTechX**, se recomienda utilizar **Apache JMeter** (con ejecución en modo CLI dentro del pipeline de CI/CD y opción complementaria de **Grafana k6** si el equipo prioriza scripts de carga como código en JavaScript).

### Explicación y justificación de Apache JMeter para EduTechX

1. **Simulación realista de picos académicos:** En una plataforma de e-learning, los mayores picos de concurrencia ocurren durante inicios de clase, cierres de entrega y **evaluaciones simultáneas**. JMeter permite modelar cientos o miles de usuarios virtuales (*Thread Groups*) ejecutando flujos completos (inicio de sesión, apertura de cursos, envío de respuestas de exámenes, consultas al panel de progreso) con tiempos de espera realistas (*Timers*) y parametrización de usuarios mediante archivos CSV.
2. **Soporte multiprotocolo acorde a EduTechX:** Además de `HTTP/HTTPS` y APIs `REST/GraphQL`, JMeter soporta pruebas directas sobre bases de datos mediante `JDBC` (útil para validar consultas pesadas de progreso académico) y `WebSockets` (mediante plugins) para probar chats e interacciones en tiempo real entre estudiantes e instructores.
3. **Automatización e integración con DevOps (CI/CD):** Aunque ofrece una interfaz gráfica amigable para que los especialistas de QA diseñen los planes de prueba (`.jmx`), su ejecución real se realiza en **modo no gráfico (CLI / headless)** integrado en Jenkins, GitHub Actions o GitLab CI, permitiendo definir umbrales de aceptación (SLA de latencia, porcentaje máximo de error) que detienen un despliegue si el rendimiento se degrada.
4. **Reportes detallados y análisis de cuellos de botella:** Genera automáticamente dashboards HTML con percentiles de tiempo de respuesta (p90, p95, p99), *throughput* (peticiones/segundo), tasa de errores y puede exportar métricas en tiempo real hacia **InfluxDB + Grafana** para que Desarrollo y Operaciones correlacionen carga con consumo de CPU, memoria y base de datos.
5. **Open-source, madura y sin costos de licenciamiento:** Reduce costos para TechSolutions, cuenta con una comunidad muy amplia, extensa documentación y una curva de aprendizaje accesible para todo el equipo de QA e ingeniería.

---

## 6. Principales vulnerabilidades de seguridad en una plataforma de e-learning como "EduTechX"

Una plataforma educativa almacena datos personales sensibles, registros académicos, evaluaciones y contenidos con derechos de autor, por lo que es un objetivo atractivo tanto para atacantes externos como para intentos de fraude interno. A continuación se detallan las principales vulnerabilidades (alineadas con **OWASP Top 10**):

### 1. Control de Acceso Roto (*Broken Access Control* — OWASP A01)
- **Descripción:** Ocurre cuando la aplicación no valida correctamente en el servidor los permisos del usuario autenticado sobre cada recurso o acción.
- **Impacto en EduTechX:** Un estudiante podría modificar un identificador en la URL o petición API (ataque **IDOR**) para ver calificaciones de otros compañeros, acceder a cursos pagos sin inscripción, descargar exámenes antes de su publicación o escalar privilegios hacia funciones de instructor/administrador.
- **Mitigación clave:** Control de acceso basado en roles (RBAC) aplicado siempre en el backend, denegación por defecto y validación estricta de propiedad del recurso.

### 2. Inyección SQL (*SQL Injection* — OWASP A03)
- **Descripción:** Se produce cuando los datos ingresados por el usuario se concatenan directamente en consultas SQL sin parametrización ni saneamiento adecuado.
- **Impacto en EduTechX:** Un atacante podría extraer la base de datos completa de usuarios y correos, alterar sus propias notas en evaluaciones, omitir el inicio de sesión o eliminar tablas completas del sistema.
- **Mitigación clave:** Uso obligatorio de consultas parametrizadas (*Prepared Statements*), ORM seguros, principio de mínimo privilegio en el usuario de base de datos y validación de entradas.

### 3. Cross-Site Scripting (*XSS* — OWASP A03)
- **Descripción:** Permite inyectar código JavaScript malicioso en páginas vistas por otros usuarios cuando la plataforma no codifica ni sanea el contenido generado por usuarios.
- **Impacto en EduTechX:** Es especialmente crítico debido a las funciones de **interacción con instructores y compañeros** (foros, chats, comentarios, perfiles o entregas de tareas). Un *XSS almacenado* en un foro podría robar cookies/tokens de sesión de un instructor, redirigir a sitios de *phishing* o ejecutar acciones no autorizadas en su nombre.
- **Mitigación clave:** Codificación contextual de salidas, saneamiento estricto de HTML enriquecido, cookies con atributos `HttpOnly`, `Secure` y `SameSite`, y encabezados `Content-Security-Policy (CSP)`.

### 4. Fallas de Identificación y Autenticación (*Identification and Authentication Failures* — OWASP A07)
- **Descripción:** Debilidades en el manejo de contraseñas, sesiones o mecanismos de inicio de sesión (contraseñas débiles, ausencia de límite de intentos, tokens predecibles o sesiones que no caducan al cerrar sesión).
- **Impacto en EduTechX:** Facilita ataques de fuerza bruta o *credential stuffing*, permitiendo la suplantación de estudiantes en evaluaciones o el secuestro de cuentas de instructores y administradores.
- **Mitigación clave:** Autenticación multifactor (MFA) especialmente para instructores/administradores, políticas robustas de contraseñas, bloqueo/rate-limiting ante intentos fallidos y gestión segura de tokens JWT/sesiones.

### 5. Fallas Criptográficas y Exposición de Datos Sensibles (*Cryptographic Failures* — OWASP A02)
- **Descripción:** Uso de algoritmos obsoletos, ausencia de cifrado en tránsito o almacenamiento inseguro de información confidencial.
- **Impacto en EduTechX:** Exposición de datos personales (PII), historial académico, contraseñas en texto plano o con hashes débiles (MD5/SHA-1), e interceptación de tráfico en redes Wi-Fi públicas utilizadas por estudiantes.
- **Mitigación clave:** HTTPS/TLS 1.2+ obligatorio (con HSTS), hashing de contraseñas con algoritmos adaptativos (`Argon2id` o `bcrypt`) y cifrado de datos sensibles y respaldos en reposo (AES-256).

### 6. Falsificación de Peticiones en Sitios Cruzados (*CSRF*) y Configuración de Seguridad Incorrecta (*Security Misconfiguration* — OWASP A05)
- **Descripción:** *CSRF* engaña al navegador de un usuario autenticado para ejecutar acciones sin su consentimiento; la configuración incorrecta incluye permisos excesivos en la nube/servidor, mensajes de error detallados (*stack traces*), encabezados de seguridad ausentes o políticas CORS abiertas (`*`).
- **Impacto en EduTechX:** Cambios no autorizados de correo/contraseña, envío involuntario de evaluaciones o filtración de arquitectura interna y credenciales por archivos de configuración expuestos.
- **Mitigación clave:** Tokens anti-CSRF y cookies `SameSite`, endurecimiento (*hardening*) de servidores y contenedores, manejo genérico de errores y automatización segura de configuraciones.

### 7. Carga Insegura de Archivos (*Unrestricted File Upload*)
- **Descripción:** Falta de validación adecuada en los formularios donde los usuarios suben documentos, tareas o fotos de perfil.
- **Impacto en EduTechX:** Un usuario malicioso podría cargar archivos ejecutables, *web shells* o documentos con *malware* que comprometan el servidor o infecten a los instructores al descargar las tareas.
- **Mitigación clave:** Lista blanca estricta de extensiones y tipos MIME reales, renombrado aleatorio de archivos, límites de tamaño, escaneo antivirus y almacenamiento fuera del directorio ejecutable del servidor web (por ejemplo, en almacenamiento de objetos aislado).

### 8. Componentes Vulnerables y Desactualizados (*OWASP A06*) y Falta de Registro y Monitoreo (*OWASP A09*)
- **Descripción:** Dependencias de terceros (frameworks, librerías JS, reproductores de video, editores de texto) con vulnerabilidades conocidas sin parchear, sumado a la ausencia de logs y alertas de seguridad.
- **Impacto en EduTechX:** Compromiso masivo de la plataforma mediante exploits públicos conocidos y detección tardía de intrusiones o fraudes masivos en exámenes.
- **Mitigación clave:** Análisis automatizado de composición de software (SCA, ej. Dependabot/OWASP Dependency-Check) en el pipeline CI/CD, actualizaciones periódicas y monitoreo centralizado (SIEM) con alertas ante comportamientos anómalos.

### 9. Denegación de Servicio (*DoS / DDoS*)
- **Descripción:** Saturación intencional de recursos de red, CPU o base de datos mediante tráfico masivo o peticiones costosas repetitivas.
- **Impacto en EduTechX:** Interrupción de la plataforma en momentos críticos (exámenes finales o clases en vivo), afectando directamente la disponibilidad y reputación de TechSolutions.
- **Mitigación clave:** Uso de WAF/CDN con protección anti-DDoS, *rate limiting* por IP/usuario, caché de contenidos estáticos y autoescalado en infraestructura.
