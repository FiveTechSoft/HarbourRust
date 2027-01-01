# HarbourRust V0054C — Header, LUpdate y NetErr
Base acumulada: V0046 + V0054A + V0054B. V0054B validado por Benjamín
en Windows: 21 PASS, 0 FAIL, 2 SKIP. Instalar solamente sobre esa base.

## Auditoría y decisión arquitectónica
HarbourBuilder original (vendor/harbourbuilder/source/core/classes.prg)
usa NetErr(.T.) en AppShowError para fallos recuperables EG_OPEN y
EG_APPENDLOCK; su TDBFTable hereda TDatabase. En HarbourRust se amplía
la clase existente gui/dbftable.prg, y se reutiliza el runtime RDD y
el metadato DbInfo. No se crea otro lector DBF, otra clase ni otro motor
de bloqueo. Referencias de semántica: Harbour core, src/rdd/dbcmd.c
(NETERR, HEADER, LUPDATE), y https://harbour.github.io/doc/ .
No se ha ejecutado un binario del Harbour original.

## Funciones nativas
- Header(): número de bytes de cabecera DBF (incluye descriptores
  y terminador), cero sin tabla, reaprovecha DbInfo(3).
- LUpdate(): fecha almacenada en la cabecera DBF, no fecha del sistema
  ni mtime del archivo. Fecha vacía si no hay tabla o el valor no es
  válido; reaprovecha DbInfo(4). Snapshot actual, no fuerza refresco.
- NetErr([lNew]): flag lógico global al runtime nativo (single-thread).
  Retorna el valor anterior, y con argumento lógico lo actualiza.
  Sin argumento o con NIL consulta sin modificar. USE y DBAPPEND
  nativos reinician el flag. El bloqueo individual RLock/FLock no
  cambia NetErr. Los valores de otros tipos no se admiten en la llamada
  global tipada.

## Extensiones explícitas para no romper seguridad previa
El runtime tradicional de HarbourRust aborta USE/APPEND ante fallos
de escritura, apertura y bloqueo. Cambiar retroactivamente ese contrato
podría permitir a aplicaciones existentes continuar después de un fallo.
Por eso se mantiene intacto y se ofrecen dos extensiones opt-in:
- HrDbTryUseArea(.T., cRDD, cFile [, cAlias, lShared, lReadOnly]):
  mismo motor, requiere NEW literal, mismo conjunto de drivers y flags.
  Devuelve .F. y NetErr()=.T. para conflicto de compartición comprobado
  en apertura/snapshot inicial del DBF (errno EAGAIN/EACCES para flock
  o rango; Win32 ERROR_SHARING_VIOLATION/ERROR_LOCK_VIOLATION).
  Sólo retorna tras limpieza exitosa; restaura el área previa.
  .T. si abrió, NetErr()=.F. No convierte errores de ruta, archivo
  inexistente, formato, memoria, área agotada, alias duplicado, memo,
  CDX posterior o cierre en errores recuperables.
- HrDbTryAppend(): devuelve .F. y NetErr()=.T. cuando una tabla
  compartida escribible requiere FLock y no lo tiene. No toca registros,
  no toma el lock automáticamente. Con permiso existente, comparte
  toda la ruta de append y devuelve .T. y limpia NetErr. Los demás
  errores mantienen su diagnóstico fatal; sin FLock, la verificación
  del resto de requisitos de escritura se pospone hasta el nuevo intento.
  No es una implementación completa del manejador de errores Harbour.

## Biblioteca
Activar -DHR_DBF_NETERR para los métodos Header(), LUpdate(), NetErr()
de TDBFTable. Los dos metadatos usan EnterArea y restauran la selección,
con 0/fecha vacía al cerrar. NetErr es independiente del objeto/área y
los argumentos lógicos opcionales actualizan el estado; otros se
interpretan como consulta en el método. Las extensiones Try son globales;
no se cambia el contrato de Open()/Append() de la clase original.
Las funciones añadidas son nativas Linux/Win64; --harbour-rdd,
Mac/Android y callbacks multihilo no están cubiertos.
ABI anterior conservada; tres entradas escalares nuevas:
hrdbf_app_try_open (5 argumentos), hrdbf_app_try_append (0),
hrdbf_app_neterr (1). Header/LUpdate usan la ABI existente de DbInfo.
Generar ASM Windows antes de compilar: marcador HRDBF_V0054C_NETERR.
El ZIP no trae ejecutables, ASM Windows antiguo ni fuentes ajenas.

## Validación Windows
~~~powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0054C_NetErr_incremental.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
python .\tests\dbf-v0008\check_v0054c_win_abi.py --asm
if ($LASTEXITCODE -ne 0) { throw 'Error ABI' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_v0054c_neterr.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error V0054C' }
$report = ".\tests\reports\V0054C-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
if ($LASTEXITCODE -ne 0) { throw 'Regresion DBF' }
~~~

## Validación local
Cargo release compiló con 9 warnings previos. Prueba específica nativa PASS
(incluye clase y rechazo de argumentos; archivos inalterados salvo append
exitoso). ELF directo PASS. Bloqueos DBF/DBT/FPT independientes PASS.
Win64 GCC ms_abi mock PASS, no se generó PE64 ni se ejecutó Windows.
Gate Linux acumulado: 31 PASS, 0 FAIL, 2 SKIP (SDK Harbour no suministrado).
Ver docs/evidence/DBF-V0054C/. Pendiente validación física Windows,
Harbour externo real, Android y aprobación del usuario.
