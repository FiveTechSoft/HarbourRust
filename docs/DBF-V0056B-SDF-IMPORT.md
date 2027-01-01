# HarbourRust V0056B — APPEND FROM SDF
Base: V0055B acumulada + V0056A. Aplicar primero el ZIP V0056A.

## Uso
```harbour
FUNCTION Main()
   USE Clientes
   APPEND FROM "NuevosClientes.txt" SDF
   CLOSE DATABASES
RETURN NIL
```
Se admite APPEND FROM nombre SDF o APPEND FROM (cRuta) SDF. Si no se
indica extensión, el comando agrega .txt y HrDbImportSdf(cRuta) agrega
.sdf. Ambos admiten .txt/.sdf y rechazan otras extensiones. El comando
aborta ante rechazo; la función retorna .F. sin cambios ante rechazo
previo a publicación, .T. ante éxito incluso con entrada vacía.

```harbour
LOCAL oTabla := TDBFTable():New()
oTabla:cFileName := "Clientes.dbf"
oTabla:cAlias := "CLIENTES"
oTabla:lReadOnly := .F.
oTabla:lShared := .F.
IF oTabla:Open()
   IF !oTabla:ImportSdf("NuevosClientes.txt")
      ? oTabla:cLastError
   ENDIF
   oTabla:Close()
ENDIF
```
Activar -DHR_DBF_SDF para ExportSdf e ImportSdf de la clase existente.
Restauran el área seleccionada del llamador y conservan API anterior.
No se ha creado un nuevo motor o clase ni modificado aplicaciones.

## Contrato del subconjunto SDF
- Descriptores de la tabla destino en orden físico, exactamente su ancho
  por campo, sin delimitadores ni cabecera. C conserva bytes y espacios,
  N/F decimal exacto, D YYYYMMDD/espacios, L T/F o '?' y blanco (F).
  Se normalizan escala numérica y lógico utilizando encoders existentes.
  Se rechazan overflow, escala excesiva, fechas inválidas y controles
  (TAB sí se admite, CR/LF dentro de campo no).
- Acepta CRLF o LF tras una fila completa y una última fila sin salto;
  EOF DOS 0x1A opcional sólo al final. Rechaza filas cortas, filas largas,
  saltos faltantes entre filas, CR aislado, BOM y filas incompatibles.
  Archivo vacío: éxito sin tocar tabla ni cursor.
- Entrada sin conversión de codepage. Los registros nuevos siempre están
  activos, no preservan marcas de borrado. Tras éxito no vacío el
  puntero queda en el último agregado, BOF/EOF/Found falsos, misma área.
- Sólo DBF nativo 0x03 C/N/F/D/L, escritura exclusiva, sin índices
  adjuntos o hermanos, filtros o relaciones. No memos ni campos otros.
  Es la misma política de V0055B y V0053; no se aceptan cláusulas
  FIELDS/FOR/WHILE/NEXT/RECORD/REST. Sin Harbour externo/Android/macOS.
- Se valida el snapshot completo antes de publicar y se verifica la
  imagen DBF resultante. Se preservan registros previos/encabezado,
  excepto contador y fecha al importar, y archivos de entrada.
  La publicación existente no es WAL ni atómica ante fallo de E/S
  o corte eléctrico; cualquier fallo tras iniciar escritura es fatal.
  Se requiere respaldo previo en producción. Límite de 1 GiB de
  entrada e imagen destino, sin streaming. Bloqueos Linux cooperativos.

## Arquitectura y ABI
Mismo parser de comandos, dispatch y codegen de V0055; el runtime
hrdbf_transfer.h añade lector fijo y comparte la preparación,
validación, encoders, snapshot, memoria y publicación con CSV.
Nueva entrada hrdbf_app_import_sdf(path,len,strict) sin cambiar ABI
anterior. Win64 requiere regeneración ASM, marcadores V0056A_SDF
y V0056B_SDF_IMPORT. ZIP incluye ASM Linux + receta y no binarios
ni ASM Windows obsoleto. No se reclama compatibilidad integral
con Harbour real sin oracle ejecutado.

## Validación Windows
```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0056A_SDF_Export_incremental.zip" -DestinationPath (Get-Location).Path -Force
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0056B_SDF_Import_incremental.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
python .\tests\dbf-v0008\check_v0056a_win_abi.py --asm
if ($LASTEXITCODE -ne 0) { throw 'Error ABI V0056A' }
python .\tests\dbf-v0008\check_v0056b_win_abi.py --asm
if ($LASTEXITCODE -ne 0) { throw 'Error ABI V0056B' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
$report = ".\tests\reports\V0056B-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
if ($LASTEXITCODE -ne 0) { throw 'Regresion DBF' }
```

## Validación local
Linux x86-64: Cargo release PASS, 9 warnings anteriores; prueba específica
SDF import PASS (incluye 600 filas, clase, roundtrip exacto, campos de
control, fechas, filas de largo inválido, guards, archivos inalterados
ante rechazo, registros físicos y recuperación de selección).
Win64 GCC ms_abi mock PASS (no PE64). Windows físico y aprobación del
propietario pendientes.
ELF directo con ensamblador interno: PASS export/import/roundtrip.
Matriz acumulada Linux: 39 PASS, 0 FAIL, 2 SKIP (oracle y puente
Harbour real sin herramientas). Los tests específicos CSV V0055A/B
pasaron con el nuevo compilador. Evidencia en docs/evidence/DBF-V0056B/.
