# HarbourRust V0011 — B01/B09 parciales03 (candidato)
Base: V0011 con B01_B08_B09_parciales02 y B08_parciales02_fix01.
Aplicar con todos los procesos DBF cerrados, sobre una copia de respaldo.
No modifica clases, firmas de usuario, ni formatos físicos DBF/DBT/FPT.

## B01 — creación desde descriptores tipados con RDD externo
- El compilador admite dbCreate(cFile,aStruct) en --harbour-rdd, conservando
  la representación DArr2, sus restricciones de tipos y el validador
  de estructura original. Se transfiere al VM un array Harbour normal
  con los cuatro descriptores por campo, y se llama DBCREATE del RDD.
- Solo estructuras planas C/N/D/L sin memo en este nuevo adaptador.
  Rechaza rutas inválidas, estructura inválida y memo antes de llamar al RDD.
  No altera la creación memo existente nativa.
- Nuevo test local check_rdd_create_rows.py: ensamblador real del validador,
  puente C real extraído y VM simulado; comprueba valores, ciclo de vida,
  rechazo de campos duplicados, ruta inválida y memo fuera del alcance.
- Se agrega dynamic_structure en modos RDD estático y DLL al gate Windows.
  No implica arrays Dyn genéricos, amplio soporte de creación externa
  ni compatibilidad con todos los tipos de campo. Falta validar con Harbour.

## B09 — RLock y memos DBT/FPT compartidos sin bolsa
- El mismo lock por registro admite tablas con memos en modo 3.
- Antes de asignar un bloque de memo, se toma el guard DBF exclusivo y
  se relee solo el snapshot memo actualizado. Se reutiliza el escritor
  existente, append-only; no se invalida el puntero al registro DBF.
  El guard se libera después de publicar el bloque; el RLock sigue
  protegiendo el registro hasta dbUnlock/Close. Bloques previos no se
  reutilizan: dos procesos pueden actualizar memos de registros distintos.
- Se conserva FLock para Append. Los bloqueos externos, bolsas compartidas,
  recuperación de caída durante escritura, transacción multiarhivo y
  lecturas vivas no se implementan. Una interrupción entre asignar memo
  y publicar puntero DBF puede dejar un bloque huérfano; no se promete
  atomicidad ni durabilidad tras fallo físico. No mezclar escritores
  externos ni versiones distintas del runtime sobre datos reales.
- El gate de dos procesos verifica contención de registro, concurrencia,
  conservación de bloques previos y tercer registro, repetición de
  escritura, rechazo de acceso a registro ajeno y reapertura en ambos
  tipos de memo. Se añade prueba PRG Windows memo_record_lock.

## Pruebas locales
Linux x86-64: generador ASM y enlace GNU as limpios, diez suites DBF
anteriores PASS (advanced_orders, multi_orders, createindex_native,
cdx_legacy, shared_lock, linux_write, rdd_symbols 35/35, fpt, metadata,
rows); check_rdd_create_rows PASS con VM simulado. El gate de concurrencia
ampliado pasó cinco ejecuciones adicionales. Sintaxis Python verificada.
Sin Cargo, MinGW, Windows ni Harbour en el entorno: ni compilador Rust
ni rutas PE/VM reales se han validado aquí. No se declara aprobado.
ASM Linux generado incluido. Windows debe regenerarse antes de Cargo.

## Prueba requerida en Windows PowerShell
Desde C:\Rust\HarbourRust\HarbourRust-main, extraer el incremental.
```powershell
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'ASM' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\dbf-v0008\gate.ps1
if ($LASTEXITCODE -ne 0) { throw 'DBF base' }
python -u .\tests\dbf-v0008\check_classes_rdd.py --compiler $hbc --harbour C:\hb30 --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Clases RDD' }
python -u .\tests\dbf-v0008\check_b07_b09_windows.py --compiler $hbc --harbour C:\hb30 --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'B01/B07/B08/B09' }
python -u .\tests\dbf-v0008\check_shared_lock.py --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Concurrencia' }
```
Metas: base 9/9, clases 25/25, nueve casos PRG B01/B07/B08/B09,
cinco grupos del gate multiproceso. Verificar resultados reales.

## Pendientes no cerrados
B01: arrays Dyn genéricos y otras estructuras/tipos con RDD externo.
B08: NTX numérico, CDX descendente, UNIQUE, FOR, expresiones generales,
interoperabilidad de formatos nuevos (requiere Harbour de referencia).
B09: índices con escritura compartida, bloqueo compatible con Harbour,
lecturas vivas y recuperación ante fallos. No se reduce la seguridad ni
se cambia el formato de índice a ciegas. Este incremento no es un 100%.
