# HarbourRust V0053 — APPEND FROM DBF (perfil nativo 1)

Base real: V0052B, incluida en el respaldo de Benjamín llamado
HarbourRust_V0045.zip. El reporte Windows V0052B de 31/12/2026 registra
15 PASS, 0 FAIL, 2 SKIP. Ese reporte corresponde a la base, no a V0053.

## Uso

```harbour
USE "destino.dbf" EXCLUSIVE
APPEND FROM "origen.dbf"
APPEND FROM (cArchivo)
? HrDbAppendFrom(cArchivo) // .T. o .F. antes de modificar
```

Se admite también un nombre simple sin comillas ni extensión
(`APPEND FROM origen`); el runtime añade .dbf si falta la extensión.
La forma de comando aborta con diagnóstico si se rechaza la transferencia;
la función lógica permite al programador gestionar rechazos previos a
escritura. Con `-DHR_DBF_IMPORT`, la original TDBFTable incorpora
`AppendFrom(cPath)`: conserva el área del llamador, retorna lógico y
actualiza cLastError. No se agregan clases ni se cambia el diseño GUI.

## Alcance y protección

- DBF 0x03 nativo x86-64 Linux/Windows; campos C/N/F/D/L, mismo orden,
  nombre, tipo, longitud, decimales, offset y byte de codepage de los campos.
  No hay conversión de codepage, asignación por nombre entre estructuras
  diferentes, truncamiento, conversión ni normalización de valores.
- Origen exclusivo de sólo lectura, sin ocupar área de trabajo. Copia
  física de registros, en orden de archivo; SET DELETED ON excluye los
  marcados, OFF conserva la marca de borrado. Este es el contrato nativo
  del incremento, no se ha comparado con Harbour externo real.
- Destino exclusivo de escritura, sin índices abiertos, previamente
  cerrados ni siblings NTX/CDX reconocibles; sin filtro ni relaciones.
  No puede detectar índices arbitrarios no abiertos con otro nombre o
  ruta. El usuario debe usar una copia de destino realmente sin índices.
- Memos, flags no soportados, archivos incompatibles/malformados,
  conflictos de apertura, rutas inválidas y tablas mayores de 1 GiB
  se rechazan antes de modificar el archivo. No se admite origen
  previamente abierto ni el mismo archivo bajo otro nombre que comparta
  el bloqueo del adaptador. En Linux, sólo peers nativos cooperantes.
- Se copia la imagen prospectiva, se valida con el lector existente,
  se actualiza fecha/contador y se publica mediante el escritor exclusivo
  existente. Conserva registros anteriores y descriptores; se posiciona
  en el último registro nuevo. Fuente vacía/sin registros visibles:
  éxito sin modificación, conserva cursor.
- No existe WAL/atomicidad ante fallo físico. La publicación escribe
  cuerpo, cabecera y truncado. Si falla después de escribir, el runtime
  aborta solicitando restaurar un respaldo; no retorna falso y permite
  seguir con un estado posiblemente inconsistente. Usar datos sintéticos
  o copias y hacer dbCommit() cuando se requiera persistencia.
- Consumo memoria hasta imagen fuente + destino actual + imagen nueva
  (límite por imagen 1 GiB). Operación síncrona, no se garantiza rendimiento
  para tablas grandes. Pendiente: CSV/SDF, cláusulas FIELDS/FOR/WHILE,
  equivalencia de Harbour, memos, índices, paralelismo, fallos inyectados,
  Mac/Android y puente Harbour externo.

## Implementación

Se amplía runtime/hrdbf_transfer.h y se reutilizan apertura/cierre
hrdbf_file_open/close, hrdbf_file_stamp, hrdbf_open,
hrdbf_file_replace_image y el detector de índices hermanos derivado de
PACK/ZAP. Se añade el nuevo ABI sin alterar firmas existentes. El
compilador integra el comando declarativo y la función tipada; su uso
en Windows requiere regenerar el ASM. Sólo se entrega blob Linux
regenerado, no binarios ni archivos de pruebas generados.

## Validación en Windows

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0053_import_incremental.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM DBF' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_v0053_import.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error V0053' }
$report = ".\tests\reports\V0053-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
if ($LASTEXITCODE -ne 0) { throw 'Regresion DBF' }
```

Si Cargo falla **sólo** por long_running_const_eval, repetir con
`$env:RUSTFLAGS='-A long_running_const_eval'` como ya se documentó en
V0051; no desactiva la comprobación LF. Restaurar la variable después.
Windows, real Harbour y aprobación final del propietario pendientes.

## Resultados locales

- Generación ASM Linux y hashes de sus 22 dependencias: PASS.
- Cargo release: PASS, 9 warnings previos. Primer intento bajo Rust local
  necesitó la opción documentada para long_running_const_eval.
- check_v0053_import.py: PASS. Incluye conservación física de registros,
  payloads C/N/D/L, marcas de borrado, selección de área, importación vacía,
  prohibición de autoimportación, fuente abierta, esquema/codepage inválido,
  fuente corrupta, memo, read-only/shared, índices, filtro, relación y
  rechazo de cláusulas/argumentos no admitidos. Reapertura independiente.
- Smoke ELF directo sin --external-as: PASS. Windows con ASM anterior es
  rechazado expresamente al compilar la nueva llamada (no prueba Win64).
- Gate acumulado Linux: 24 PASS, 0 FAIL, 2 SKIP (Harbour real y puentes).
  Matriz B15F: 13/13, incluyendo GUI y Win64 simulados, no Windows real.
  Ver docs/evidence/DBF-V0053/. No se certifica el incremento en Windows
  hasta que Benjamín compile y ejecute las pruebas en su equipo.
