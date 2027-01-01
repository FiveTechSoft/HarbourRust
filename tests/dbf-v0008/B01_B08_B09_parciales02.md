# V0010 — B01/B08/B09 parciales 02

Base obligatoria, confirmada por Benjamín en Windows: V0010 + B07 + B08 +
B09 + B09_fix01 + B08_B09_parciales01 (40/40 casos de ese incremento).
Actualizar todos los ejecutables participantes y cerrar las áreas DBF
antes de aplicar. No se modifican clases, firmas públicas o sintaxis de
aplicaciones. No instalar sobre datos de producción sin copia y validación.

## B01 — descriptores de campos con cadenas tipadas

- AAdd(aStruct,{cNombre,cTipo,nAncho,nDec}) y la construcción inicial
  anidada con esas variables/expresiones tipadas. Se conserva DArr2:
  los nombres/tipos literales son tag 2 de almacenamiento estático;
  las cadenas de ejecución son copias propias tag 4, reutilizando el
  mecanismo de copia de DATA. El constructor DBF reconoce ambos tags.
- Se libera la propiedad de celdas al reducir ASize, al reemplazar una
  fila o una celda y al destruir la matriz. No se cambia el formato DBF
  ni se agregan funciones auxiliares en la aplicación.
- check_rows.sh comprueba aceptación de tag 4, rechazo de tag inválido,
  estructura resultante y validación anterior. dynamic_structure.prg
  prueba alias independientes de las cadenas después de reasignación,
  construcción inicial, AAdd, ASize y dos creaciones. El PRG está
  pendiente de ejecución con Cargo/hbc de Windows.
- Limitación: no se implementa aún una matriz Dyn arbitraria procedente
  de objetos, llamadas que devuelvan un arreglo genérico o celdas NIL/
  automodificables de tipos desconocidos; los nombres y tipos deben
  producir cadenas tipadas y los anchos/decimales I64. RDD externo no
  amplía dbCreate en este incremento. No se certifica toda la semántica
  de copia de arrays Harbour.

## B08 — NTX más de dos niveles, claves CDX compuestas

- Reemplaza el límite artificial de dos niveles con construcción
  recursiva de árbol B equilibrado. Cada separador es una entrada real,
  no duplicada. Se calcula el número exacto de páginas antes de escribir.
  Límite 64 MiB sin cambios; ordenación de montón O(n log n).
- Conserva el formato de 1024 bytes, encabezado, slots y puntos de
  navegación. El gate verifica profundidad real >=3, 2400 registros
  descendentes, búsqueda, modificación y reapertura.
- CDX: INDEX ON CAMPO1 + CAMPO2 TAG NOMBRE para dos campos C, longitud
  combinada <=240; admite también dbCreateIndex(cBag,"CAMPO1+CAMPO2").
  Se conserva la expresión en el TAG y el orden se reconstruye cuando
  cambia cualquiera de sus campos, incluso en bolsa con un solo TAG.
  Los campos conservan su relleno y comparación en bytes.
- La compatibilidad de estas nuevas imágenes con otras versiones de
  Harbour no se ha verificado por intercambio de archivos.
- Pendiente: NTX numérico, CDX descendente/UNIQUE/FOR y evaluación de
  expresiones arbitrarias. La decisión es no escribir formatos sin
  especificación/oráculo comprobable.

## B09 — varias reservas por área y memos compartidos bajo FLock

- RLock() reserva hasta 256 registros por área. Volver a bloquear un
  registro propio es idempotente; un fallo sobre un registro ajeno no
  libera los anteriores. dbUnlock()/dbUnlockAll() liberan todas las
  reservas del área/áreas. FLock exige que no queden reservas previas.
- DBT (0x83) y FPT (0xF5) sin bolsa ni flags de encabezado: apertura
  compartida de escritura y actualización de ambos snapshots bajo el
  guard DBF. FLock serializa modificaciones y apéndices de memos. RLock
  sobre una tabla memo compartida retorna falso salvo con FLock propio.
  No se promete concurrencia por registro en tablas memo.
- Linux DBT verifica el puntero de siguiente bloque antes de escribir,
  como ya hacía Windows; evita sobrescribir bloques existentes.
- Gate multiproceso: 2 actores con varias reservas y conflicto por
  registro, append y FLock; dos actores agregan valores distintos en
  DBT y FPT preservando punteros y bloques previamente escritos.
- Mantiene rechazo de bolsas hermanas NTX/CDX en shared write. No se
  admite escritura compartida de índices externos desconocidos.
- Protocolo cooperante propio: no mezclar versiones del runtime ni
  escritores Harbour externos. No hay bloqueo interoperable, WAL,
  atomicidad de varios archivos ni recuperación de un proceso muerto
  durante una escritura física. Snapshots no son lecturas vivas.
  Los índices compartidos siguen pendientes.

## Pruebas ejecutadas

Linux x86-64, GCC + ASM nativo con GNU as. Pasaron las diez suites:
check_advanced_orders.py, check_multi_orders.py, check_createindex_native.py,
check_cdx_legacy.py, check_shared_lock.py, check_fpt.sh, check_metadata.sh,
check_rows.sh, check_linux_write.py y check_rdd_symbols.py (34/34).
No se dispone de Cargo/Rust ni Windows/MinGW aquí. La compilación de
los cambios del front-end Rust y los wrappers Win64 y la ejecución de
los PRG se deben verificar en el equipo de Benjamín. No aprobado todavía.

## Aplicación y prueba Windows (PowerShell)

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -Path "$env:USERPROFILE\Downloads\HarbourRust_V0010_B01_B08_B09_parciales02.zip" -DestinationPath (Get-Location).Path -Force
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
if ($LASTEXITCODE -ne 0) { throw 'Clases' }
python -u .\tests\dbf-v0008\check_b07_b09_windows.py --compiler $hbc --harbour C:\hb30 --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'B01/B07/B08/B09' }
python -u .\tests\dbf-v0008\check_shared_lock.py --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Concurrencia' }
```

Objetivos: 9/9 base, 25/25 clases, 6/6 PRG nuevos y previos, tres PASS
en gate C multiproceso (DBF, DBT, FPT). La compilación Windows regenera
el ASM desde las fuentes incluidas. El ZIP no contiene ejecutables.
