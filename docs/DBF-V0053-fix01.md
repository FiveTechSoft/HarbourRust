# V0053 fix01 — enlace ABI Windows de APPEND FROM

Base: V0053 incremental. Benjamín informó que el ensamblador Win64
(725450 bytes) y Cargo release (35.31 s, 9 warnings) terminaron, pero
la primera ejecución de check_v0053_import.py abortó con
"hbc: APPEND FROM rejected".

Causa identificada en fuentes: se agregó el thunk de tres argumentos
al generador Windows sin el correspondiente #define en
runtime/hrdbf_embedded_windows.c. Esto generaba el cuerpo C con nombre
del punto de entrada SysV, no el nombre Win64 al que llama el thunk.
El generador anterior permitía el símbolo duplicado y el destino
incorrecto. No era necesario relajar ninguna protección del DBF.

Se añade #define hrdbf_app_append_from hrdbfw_app_append_from.
El generador valida las 81 correspondencias cuerpo/entrada antes de
publicar ASM y rechaza símbolos perdidos o duplicados. El compilador
exige marcador HRDBF_V0053_IMPORT_FIX01 para no usar el ASM anterior.
check_v0053_win_abi.py valida el mapeo de las 81 funciones y
(--asm) los labels únicos y el call de cada thunk real generado.
La opción --mock ejercita los tres argumentos y retorno de APPEND FROM
bajo GCC ms_abi en Linux (no es PE64). Se incorpora al gate acumulado.

La lógica de importación, fuente C Linux, blob Linux y pruebas
funcionales V0053 no cambian. Se conserva el contrato y los límites:
DBF 0x03, sin memos/índices, estructura compatible, sin transacciones.
No se distribuye el blob Win64: regenerar en Windows.

## Windows, aplicar sobre V0053

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0053_import_fix01.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM DBF' }
python .\tests\dbf-v0008\check_v0053_win_abi.py --asm
if ($LASTEXITCODE -ne 0) { throw 'Error ABI V0053' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_v0053_import.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error V0053' }
$report = ".\tests\reports\V0053-fix01-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
```

La regeneración Win64 y la ejecución real están pendientes de
Benjamín; el host de desarrollo Linux no tiene MinGW ni Wine.

## Evidencia local de fix01

- Cargo release PASS (9 warnings previos, opción de const eval como V0053).
- V0053 APPEND FROM Linux real PASS tras recompilación.
- 81/81 correspondencias de fuente; thunk import con GCC ms_abi PASS.
  Puentes anteriores B16C y B12A/B12B1/B12B2 PASS en el mismo tipo de mock.
- Validación del generador rechaza ausencia o colisión de símbolo sobre
  la porción C del blob Win64 anterior; acepta forma correcta sintética.
  80/80 wrappers anteriores del blob V0052B revisados.
- Rechazo compilador de ASM Windows desactualizado comprobado.
- No se repitió el gate acumulado Linux completo para fix01 (V0053 tenía
  24 PASS, 0 FAIL, 2 SKIP). El gate incluye ahora la verificación ABI
  adicional. Windows nativo todavía pendiente de pruebas.
