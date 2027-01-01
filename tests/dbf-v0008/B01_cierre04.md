# HarbourRust V0011 — B01 cierre04 (candidato a validación)
Base: V0011 más el incremental B01_B09_parciales03 aprobado por el usuario.
Este ZIP contiene únicamente archivos nuevos o modificados de B01. No
modifica B08/B09, las clases de aplicación ni los formatos de índices.

## Cambios
- dbCreate(cFile,aStruct[,cRDD]) acepta una matriz DArr2, un resultado
  de función/mensaje que tenga representación de matriz admitida, y Dyn
  con matriz de celdas etiquetadas (tag 8 o registro tag 16). Adaptación
  sin asignaciones de heap, sin modificar el origen.
- Los descriptores con valores escalares Dyn se evalúan con el mecanismo de
  propiedad de DATA, copiando cadenas prestadas. El constructor existente
  rechaza forma, tipo, duplicado, nombre, longitud, decimales y tamaño inválidos
  antes de abrir el archivo. Los temporales propios se liberan.
- Se conserva el camino histórico nativo para literales medidos. El
  constructor runtime agrega M(10,0) DBT, M(4,0) con DBFCDX FPT, sello
  de modificación (=), F, I(4/8), B(8), T/@ (8); los formatos nuevos
  son descriptores de creación, no una promesa de escritura de todos
  los tipos. Se conserva C/N/D/L. C runtime 1..255, hasta 100 campos.
- RDD externo: DBCREATE recibe un array Harbour real y, si procede, el
  driver DBFNTX/DBFCDX. Se conserva el ABI anterior como wrapper. El
  motor Harbour es quien crea y decide sus formatos; se preserva el
  comportamiento por omisión para tablas sin memo.
- En Linux, creación runtime DBT reutiliza la creación exclusiva de par
  DBF/DBT con rollback existente. CDX/FPT explícito sigue siendo Windows.
  No se cambia el camino histórico Linux de memo compacto.
- Se agregan pruebas de matrices Dyn, descriptores extendidos, rechazo de
  formatos inválidos, DBT/FPT y el puente RDD real con VM simulado. El
  gate Windows añade creación desde función, descriptores Dyn y memos
  en nativo, estático y DLL con reapertura y verificación de sidecars.

## Pruebas
En Linux x64 con GCC (sin Rust ni Harbour disponibles aquí):
- check_rows.sh: PASS (ensamblador real, lector real, escritor Win32
  con APIs simuladas; ambos layouts Dyn, tipos extendidos y errores).
- check_linux_write.py: PASS (ensamblador generado, sistema de archivos
  real y función C de creación DBF+DBT extraída del runtime).
- check_rdd_create_rows.py: PASS (validador y puente C, VM simulado).
- check_rdd_symbols.py: PASS 35/35; check_metadata.sh y check_fpt.sh PASS.
- check_advanced_orders, check_multi_orders, check_createindex_native,
  check_cdx_legacy y check_shared_lock (cinco grupos) PASS.
- Validación sintáctica de las nuevas pruebas Python.
No se ha ejecutado Cargo ni compilado/ejecutado PRG con hbc real en este
entorno; el gate Windows y el probe de Dyn compartido de Linux son nuevos
y requieren aprobación. No se declara B01 100% hasta esa comprobación.

## Windows PowerShell
Desde C:\Rust\HarbourRust\HarbourRust-main, y tras extraer el ZIP:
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
if ($LASTEXITCODE -ne 0) { throw 'DBF bloques' }
python -u .\tests\dbf-v0008\check_shared_lock.py --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Concurrencia' }
```
Esperado: 9/9 DBF base, 25/25 clases, 12/12 Windows, 5 grupos concurrencia.

## Probe Linux nativo (si se dispone de Cargo)
```bash
cargo build --release
hbc="$PWD/target/release/hbc"
prg="$PWD/tests/dbf-v0008/b01_shared_dyn_linux.prg"
t=$(mktemp -d)
(cd "$t" && "$hbc" "$prg" shared_dyn && ./shared_dyn)
```
Esperado: 2 NUEVO C 2. No usar directorios con datos de producción.

## Límites
- El soporte general de clases, retorno de matrices Dyn y arrays compartidos
  depende de la cobertura existente del compilador en cada destino.
  El adaptador no habilita toda esa infraestructura en Windows.
- No se amplía la compatibilidad a todos los tipos propietarios de
  DBF ni a otros drivers; límites existentes de nombre y longitud,
  formato nativo y escritura de sellos se mantienen.
- Los tipos adicionales pasaron la prueba del lector nativo; las variantes
  RDD requieren pruebas contra Harbour real. No se cambia B08 ni B09.
