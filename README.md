# EduTechX_Kael_Avalos

Repositorio del proyecto de plataforma de e-learning **EduTechX** desarrollado para **TechSolutions**.

## Estructura del Proyecto

- `scripts/Mover-ScriptsSQL.ps1`: Script en PowerShell para transferir de forma segura archivos `.sql` con verificación de integridad SHA-256 y bitácora de auditoría (versionado en la rama `ET_MIB`).
- `db_scripts/`: Directorio de origen de scripts de base de datos `.sql` de prueba.
- `ubicacion_remota_segura/`: Directorio local que simula la ubicación remota segura de destino.
- `logs/`: Bitácora de auditoría generada durante la ejecución del script.
- `evidencias/`: Capturas de pantalla del proceso de ejecución del script PowerShell y de la creación del repositorio y rama `ET_MIB`.
- `Informe_EduTechX.md`: Desarrollo completo de las 6 preguntas del proyecto.

## Ramas del Repositorio

- `main`: Rama principal con documentación y configuración base del proyecto.
- `ET_MIB`: Rama de trabajo donde se carga y versiona el script `scripts/Mover-ScriptsSQL.ps1`.

## Cómo subir este repositorio local a GitHub

1. Crea un repositorio vacío en GitHub llamado `EduTechX_Kael_Avalos` (sin inicializar README ni `.gitignore`).
2. Ejecuta los siguientes comandos dentro de la carpeta del proyecto:

```powershell
git remote add origin https://github.com/avaloskael-ctrl/EduTechX_Kael_Avalos.git
git push -u origin main
git push -u origin ET_MIB
```
