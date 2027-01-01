# HarbourRust V0052B — Dirección, redefinición y retiro de órdenes

Base requerida: V0052A, más los incrementos anteriores (incluido V0051 fix01).
Este incremento contiene fuentes, pruebas y ASM Linux regenerado. No contiene
ejecutables, datos de usuarios ni ASM Windows obsoleto. Regenerar Windows antes
de compilar. Perfil nativo x86-64, no puente RDD Harbour.

## API y restricciones

- `OrdDescend(NIL,NIL,lDesc)`: cambia la vista del orden activo en CDX
  exclusivo (lectura y escritura) y NTX exclusivo de solo lectura. La dirección
  original en disco no cambia; la vista CDX se conserva durante reconstrucciones
  por cambios de claves y al alternar TAG. No se admite cambio con scopes activos
  ni acceso compartido. NTX de escritura queda pendiente; los empates NTX
  conservan recno ascendente. Retorna la dirección efectiva, no un indicador
  genérico de éxito.
- `OrdCreate(cBag,cTag,cKey,.T.)`: extensión explícita HarbourRust, no equivale
  al cuarto parámetro codeblock de Harbour. Redefine un TAG normal de un CDX
  ya abierto, exclusivo y modificable; no crea si el TAG o bag no existe,
  ni sustituye TAG custom, ni admite NTX. La llamada de tres parámetros
  conserva la protección contra duplicados. Usa las condiciones pendientes
  de OrdCondSet; limpia scopes del TAG sustituido, conserva los demás,
  selecciona el orden sustituido y lo lleva al inicio. Como en V0052A,
  una creación inválida produce un error de ejecución y el cambio válido
  se publica por Commit/cierre; no es una transacción.
- `OrdDestroy(cTag,cBag,.T.)`: extensión explícita HarbourRust que retira
  exclusivamente el último TAG del único bag estructural CDX abierto, en una
  tabla exclusiva y modificable. Debe estar limpio (hacer dbCommit() antes de
  retirarlo si hubo cambios). Si el TAG es ambiguo, hay otros bags/TAG, el
  CDX es independiente, la tabla es de solo lectura o existe el respaldo,
  retorna .F. sin sustituir archivos. No cambia recno. El CDX se conserva
  con sufijo `.hr-last` y solo entonces se limpia el bit estructural de la
  cabecera DBF; se intenta rollback si falla la actualización. No se elimina
  el respaldo automáticamente. Linux utiliza hardlink sin reemplazo y unlink;
  Windows MoveFileW sin reemplazo. No es una operación atómica frente a corte
  de energía, no hay WAL, y no se ha inyectado fallo de disco en las pruebas.
  Ante un fallo grave, conservar el respaldo y el DBF intactos para revisión.
  No renombrar un respaldo sobre un CDX nuevo; el respaldo solo corresponde
  al DBF en el momento del retiro.
- `OrdDestroy(cTag[,cBag])` mantiene el comportamiento anterior y protege
  el último TAG. Para borrar uno de varios TAG usar esa forma antigua.
- En TDBFTable: `ReplaceTag(cFile,cTag,cKey)` y
  `RetireLastTag(cTag,cBag)`, con `-DHR_DBF_ORDER_V0052B`. La clase
  conserva la selección de área del llamador. `SetOrderDescend` existente
  recibe la mejora sin duplicar métodos.

## Windows (PowerShell)

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0052B_orders_incremental.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_v0052b_orders.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error V0052B' }
$report = ".\tests\reports\V0052B-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
```

## Verificación

Usar exclusivamente tablas sintéticas de los tests. La verificación Windows
real queda pendiente de Benjamín. No se certifica equivalencia completa con
Harbour, ni macOS/Android. Las dos pruebas oracle/puentes reales requieren
herramientas Harbour externas y no se sustituyen por mocks.

Resultado local Linux x86-64: cargo build --release correcto (9 warnings
preexistentes), prueba V0052B PASS y smoke ELF directo PASS. Regresión acumulada:
23 PASS / 0 FAIL / 2 SKIP; matriz B15F 13/13. Evidencia en
`docs/evidence/DBF-V0052B/`. Windows: esperado 15 PASS / 0 FAIL / 2 SKIP,
pendiente de ejecución en la máquina del usuario.
