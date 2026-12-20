<#
.SYNOPSIS
    Mueve archivos de script de base de datos (.sql) hacia una ubicacion remota segura.
.DESCRIPTION
    Script desarrollado para el proyecto EduTechX (TechSolutions).
    Identifica archivos con extension .sql en un directorio de origen, calcula su hash SHA-256,
    los transfiere a una ubicacion remota segura (directorio local simulado o ruta UNC segura),
    verifica la integridad en destino antes de eliminar el origen y registra una bitacora de auditoria.
.PARAMETER RutaOrigen
    Directorio local donde se encuentran los archivos .sql a mover.
.PARAMETER RutaDestinoRemoto
    Directorio remoto seguro de destino (puede ser una ruta local simulada o una ruta de red UNC).
.PARAMETER RutaLog
    Ruta del archivo de bitacora (log) de auditoria.
.EXAMPLE
    .\scripts\Mover-ScriptsSQL.ps1 -RutaOrigen ".\db_scripts" -RutaDestinoRemoto ".\ubicacion_remota_segura"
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
                    # Solo tras confirmar integridad, eliminar el archivo en origen (completando el movimiento)
                    Remove-Item -Path $archivo.FullName -Force
                    $movidos++
                    Write-AuditLog -Nivel "OK" -Mensaje "Movido: $($archivo.Name) | SHA256 verificado: $($hashDestino.Substring(0, 16))..."
                }
                else {
                    # Si el hash difiere, eliminar copia corrupta y conservar origen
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
