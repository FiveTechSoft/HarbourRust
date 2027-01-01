# HarbourRust V0054B — información de campo y registro
Base física V0046 + incremento V0054A, validado por Benjamín en Windows
(19 PASS, 0 FAIL, 2 SKIP). V0054A debe estar instalado antes de V0054B.

## Auditoría arquitectónica
Se comparó la clase original de HarbourBuilder (source/core/classes.prg,
TDBFTable INHERIT TDatabase) y la adaptada gui/dbftable.prg. La original
no tiene DbFieldInfo, DbRecordInfo ni RecSize. El inventario B16A confirma
que las llamadas globales se rechazaban en HarbourRust. No se añade otra
clase ni otro lector de archivo. Se centraliza la implementación previamente
duplicada de metadatos de campo Linux/Win64 en hrdbf_app_fieldmeta, sin
modificar el ABI de FieldName/FieldType/FieldLen/FieldDec. RecSize usa
la consulta existente DbInfo(DBI_GETRECSIZE), no otro acceso a la cabecera.

## PRG
```harbour
#include "dbstruct.ch"
#include "dbinfo.ch"
? DbFieldInfo(DBS_NAME, 1)
? DbFieldInfo(DBS_TYPE, 1)
? DbFieldInfo(DBS_LEN, 1)
? DbFieldInfo(DBS_DEC, 1)
? DbRecordInfo(DBRI_DELETED)
? DbRecordInfo(DBRI_LOCKED, 2)
? RecSize()
```

DbFieldInfo(nInfo,nField): consulta de sólo lectura. Selector 1-4:
DBS_NAME, DBS_TYPE, DBS_LEN, DBS_DEC; reutiliza los metadatos existentes.
NIL si no hay tabla o el ordinal no es válido. No se admiten BLOB/setters.

DbRecordInfo(nInfo [,nRecord]): ordinal físico, omitido/NIL/0 selecciona
el registro actual. Selectores:
- DBRI_DELETED (1): lógico, marca de borrado; EOF actual falso.
- DBRI_LOCKED (2): lógico, área exclusiva o RLock propio. Como la convención
  Clipper/Harbour, ignora FLock; no comprueba bloqueos de otros procesos.
  Para bloqueo de archivo consultar DbInfo(DBI_ISFLOCK).
- DBRI_RECSIZE (3): longitud física del registro, incluye marca de borrado.
- DBRI_RECNO (4): ordinal consultado; para registro actual EOF devuelve recno.
- DBRI_UPDATED (5): falso, el motor escribe inmediatamente y no tiene buffer sucio.
- DBRI_ENCRYPTED (6): falso para los registros admitidos; no hay descifrado.
- DBRI_RAWRECORD (7): copia exacta de los bytes físicos del registro,
  incluye marca de borrado y punteros de memo, NO el contenido del memo.
  No se cambia selección, orden, cursor, filtros, relaciones ni locks.
  Lectura de snapshot validado; no fuerza refresco de otro proceso.
- Sin área, ordinal negativo o registro inexistente: NIL, salvo tamaño
  y número consultados (independientes de existencia) y Deleted actual en EOF.
- DBRI_RAWMEMOS y DBRI_RAWDATA, BLOB, setters, identificadores no numéricos
  y otros selectores no admitidos: rechazo explícito.
  La rawrecord se transmite con longitud; no certifica tratamiento de todos
  los tipos binarios por funciones de cadena de PRG posteriores.

RecSize(): entero, cero sin tabla; reutiliza DbInfo(7).
La semántica de referencia se consultó en:
https://github.com/harbour/core/blob/master/include/dbinfo.ch
https://harbour.vouch.info/rtl.htm (hb_dbfRecInfo)
https://www.hamor.ro/distr_ext/Doc/xHb/xHarbour%20Language%20Reference/Functions/Recsize_f.en.html
No es certificación contra un ejecutable Harbour real.

## Clase
Activar -DHR_DBF_RECORDINFO. Se amplía TDBFTable con los mismos nombres.
DbFieldInfo(nInfo,nField), DbRecordInfo(nInfo[,nRecord]), RecSize().
Se selecciona el área vinculada con EnterArea existente y se restaura
el área del llamador. Sin vínculo válido retorna NIL/NIL/0.
No se cambia el diseño ni se trasladan responsabilidades al PRG de negocio.

## ABI y límites
Nuevos puntos de entrada hrdbf_app_fieldinfo y hrdbf_app_recordinfo,
ambos retornan hrv_cell por el ABI SysV existente y reutilizan el
callback de copia. El generador Win64 valida sus cuerpos y genera
thunks de retorno oculto con el puente de copia existente.
Debe regenerarse el ASM Windows y compilar Cargo; el marcador V0054B
protege las llamadas nuevas de ASM antiguo. El ZIP contiene ASM Linux
y receta regenerados, no ASM Win64 ni binarios ejecutables.
DbFieldInfo y DbRecordInfo se rechazan con --harbour-rdd; RecSize utiliza
el seam DbInfo existente (adaptador externo no probado). Mac/Android,
Harbour externo real y Windows físico pendientes. No se cambian sus
implementaciones, ni login, File I/O, servidor web o interfaces.

## Validación Windows
```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0054B_Metadata_incremental.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
python .\tests\dbf-v0008\check_v0054b_win_abi.py --asm
if ($LASTEXITCODE -ne 0) { throw 'Error ABI' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_v0054b_metadata.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error V0054B' }
$report = ".\tests\reports\V0054B-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
if ($LASTEXITCODE -ne 0) { throw 'Regresion DBF' }
```

## Validación Linux
Cargo release PASS con 9 warnings previos (Rust 1.101.0, GCC 14.2,
RUSTFLAGS="-A long_running_const_eval").
Prueba V0054B PASS con áreas cerradas y abiertas, explícitas y actuales,
metadata de campo, EOF, cursor/área conservados, bloqueo propio y archivo,
bytes raw, clase y rechazo de argumentos; archivos sintéticos intactos.
ELF directo sin --external-as: compilación y ejecución PASS.
Thunks Win64 GCC ms_abi: PASS (mock Linux, no PE64).
Gate acumulado: 29 PASS, 0 FAIL, 2 SKIP (Harbour real sin SDK).
Después del gate se reforzó el test específico con comparación completa
del registro raw y argumento opcional omitido en la clase; volvió a pasar.
Evidencia en docs/evidence/DBF-V0054B/. Pendiente validación y aprobación
de Benjamín en Windows. La matriz GUI Linux usa mocks.
