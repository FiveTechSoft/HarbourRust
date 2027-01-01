# B16D — Exportación nativa DBF (primer alcance)

Dos extensiones de HarbourRust, no equivalencias completas de COPY TO/APPEND FROM:
- `HrDbCopyStructure(cDestino)`: crea tabla vacía con la estructura existente y mismo formato.
- `HrDbExportSnapshot(cDestino)`: exporta la imagen física completa de registros, incluso los marcados como borrados; no aplica filtros, ámbitos, orden activo ni SET DELETED.
- Ambos devuelven lógico; no abren otra área, no mueven el cursor, no cambian el origen ni reemplazan un archivo existente. Se conserva codepage y descriptor; se elimina la marca de índice estructural de la copia. No se exportan índices.
- La clase TDBFTable ya existente expone `CopyStructure(cDestino)`, `ExportSnapshot(cDestino)` con `-DHR_DBF_TRANSFER`; restauran el área seleccionada por el llamador y establecen cLastError al fallar. El preprocesador mantiene compatibles las compilaciones anteriores que no habilitan este alcance.

## Límites deliberados

Solo DBF nativo x86-64 versión 0x03, abierto exclusivamente (incluido readonly). El destino exige extensión DBF y no debe existir; no usar destinos con sidecars preexistentes. Tablas memo, apertura shared, callbacks, flags de cabecera no admitidos, RDD externo y otras plataformas quedan fuera del perfil. Usa las primitivas de creación exclusiva ya presentes en DBF. Si falla la escritura, intenta borrar únicamente el archivo nuevo; si la limpieza falla, devuelve .F. y emite diagnóstico. No ofrece garantía de publicación atómica contra corte de energía ni WAL. El snapshot ocupa temporalmente hasta otra imagen de 1 GiB (límite existente); no se midió rendimiento con tablas grandes.

No se implementó la gramática Harbour COPY STRUCTURE TO/COPY TO, importación DBF/CSV, ni transferencias en puente Harbour. No se considera B16D cerrado.

## Evidencia

Linux: generación de ASM y compilación release finalizadas; `check_b16d_export.py` pasó en el entorno de esta entrega con GNU as/ld. Comprueba bytes exactos, contador/descriptor, borrado físico, conservación de origen, selección, posición, ruta inválida, destino existente, memo y shared rechazados, y envoltura de clase. Windows real y Harbour oracle no ejecutados; el generador Windows agrega el adaptador ABI y marca de versión, requiere regeración en Windows. No se incluyen binarios ni ASM generado para Windows.

## PowerShell tras aplicar el incremento

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_b16d_export.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error B16D exportación' }
```
