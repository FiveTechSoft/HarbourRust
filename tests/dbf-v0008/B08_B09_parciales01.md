# V0010 — B08/B09 parciales 01 y correcciones de regresión

Base obligatoria: V0010 + B07 + B08 + B09 + B09_fix01, en este orden.
El ZIP es acumulativo para esta entrega, no sustituye los incrementos anteriores.
No se modifican las clases, firmas públicas ni la sintaxis existente de los PRG.

## B01 / B03 — regresiones
- El gate Windows aportado por el usuario confirmó AAdd con nombres/tipos
  literales y anchos variables. No se reimplementa esa capacidad.
- Se restaura el gate C de filas: el stub de Win32 para creación memo aborta
  explícitamente si la ruta inesperada se ejecuta (el gate cubre DBF plano).
- Linux: metadata ya no calcula el área con un stride fijo de 41576 bytes
  que quedó obsoleto al ampliar B07. El adaptador devuelve el par SysV
  RAX/RDX desde la estructura C real, como el adaptador Windows, con la
  misma ABI pública. Gate de múltiples áreas pasa de nuevo.
- **B01 permanece parcial:** nombres/tipos provenientes de variables y
  matrices Dyn arbitrarias aún no están habilitados; requieren revisar
  el ciclo de vida de las celdas en todas las operaciones de arrays.

## B08 — nuevas expresiones CDX
- INDEX ON LOWER(campoC) TAG NOMBRE y INDEX ON DTOS(campoD) TAG FECHA8.
- El mismo parser de expresiones de clave reconoce estas formas al
  crear y volver a abrir bolsas CDX; se conserva la expresión persistida
  en el TAG y se reutiliza reconstrucción multipágina existente.
- LOWER usa ASCII, DTOS usa los ocho bytes de fecha DBF convencional;
  no se agrega collation de otras páginas de códigos.
- Prueba C: 1200 registros, entrada mixta RoW0001, reapertura y
  búsqueda, última coincidencia de fecha. Se amplía el gate PRG.
- **Sigue pendiente:** expresiones arbitrarias y compuestas, NTX numérico,
  NTX de más de dos niveles, CDX descendente/UNIQUE/FOR, compatibilidad
  cruzada de las nuevas claves en Harbour 3.0/3.2.

## B09 — bloqueo por registro nativo
- Lock de registro en un intervalo reservado separado del guard de
  snapshot; FLock posee todo el intervalo. No se altera el DBF.
- RLock() obtiene el registro actual, refresca el snapshot bajo el guard;
  diferentes procesos pueden mantener registros distintos; el mismo
  registro y FLock en conflicto retornan falso.
- Escritura de campo, delete y recall requieren el lock de ese registro
  o FLock. El guard serializa la escritura física y la lectura del
  snapshot. FLock es obligatorio para Append en escritura compartida.
- Una sola reserva de registro por área: RLock repetido sobre ese registro
  es idempotente, otro registro o FLock exige dbUnlock previo. Cierre,
  dbUnlockAll y terminación del proceso liberan los locks.
- Linux usa OFD locks; Windows LockFileEx/UnlockFileEx. Ambos son protocolos
  nativos cooperantes: **no mezclar ejecutables B09 originales, esta
  revisión, Harbour u otros motores al actualizar los mismos DBF**.
- Lecturas son snapshots; refrescan al adquirir el bloqueo. No se añade
  actualización viva sin lock. No hay WAL ni recuperación multiarhivo.
- **Sigue pendiente:** varios registros bloqueados por una sola área,
  concurrencia nativa con memorias DBT/FPT o bolsas NTX/CDX, y protocolo
  interoperable Harbour. Los rechazos previos se mantienen. No usar en
  datos reales como motor multiusuario definitivo.
- La ABI de las funciones públicas del compilador sigue igual; recompilar
  el runtime ya que la estructura interna hrdbf_file cambia.

## Verificación local (Linux x86-64)
Pasaron diez suites:
check_advanced_orders.py, check_multi_orders.py,
check_createindex_native.py, check_cdx_legacy.py, check_shared_lock.py,
check_linux_write.py, check_rdd_symbols.py (34/34),
check_fpt.sh, check_metadata.sh y check_rows.sh.
El test multiproceso prueba rechazo de append sin FLock, escritura de
registro ajeno, conflicto mismo registro, locks independientes, FLock,
refresh, unlock/all, terminación, reapertura exclusiva y rechazo de bolsa.
Se regeneró el ASM Linux y se verificó con GNU as; no se ejecutó hbc
sobre Linux. El código Rust y las rutas Windows todavía requieren cargo
y MinGW: no disponibles en el entorno de entrega.

## PowerShell: aplicar y comprobar
Desde la raíz del proyecto, con respaldo de cambios propios y TODOS los
procesos DBF cerrados, aplicar el ZIP de este incremento:
```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -Path "$env:USERPROFILE\Downloads\HarbourRust_V0010_B08_B09_parciales01.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;" + $env:Path
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'ASM Windows' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\dbf-v0008\gate.ps1
if ($LASTEXITCODE -ne 0) { throw 'Gate DBF' }
python -u .\tests\dbf-v0008\check_classes_rdd.py --compiler $hbc --harbour C:\hb30 --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Regresion clases' }
python -u .\tests\dbf-v0008\check_b07_b09_windows.py --compiler $hbc --harbour C:\hb30 --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Gate B07-B09' }
python -u .\tests\dbf-v0008\check_shared_lock.py --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Concurrencia nativa' }
```
El último gate Windows compila el runtime C real con MinGW y lanza dos
procesos; el anterior prueba el PRG compilado con hbc. Son complementarios.
Objetivos: 9/9, 25/25, 5/5 y PASS del gate multiproceso. Pendiente revisar
los resultados Windows reales antes de aceptar el incremento.
