# HarbourRust V0046 B16C — RDD por defecto y apertura

Base aislada: V0045 B16B3. Esta parte añade capacidades al compilador y adaptadores DBF existentes; no introduce clases paralelas ni cambios de UI/login/servidor. La clase TDBFTable conserva su cRDD explícito y su comportamiento anterior.

## API implementada

- `RddSetDefault([cRDD])` y `DbSetDriver([cRDD])`: devuelven una cadena propia con el driver **anterior**; ausencia, NIL, cadena vacía o identificador no disponible son consultas/no-op. Sólo DBFNTX y DBFCDX registrados por este perfil, sin distinguir mayúsculas ASCII. Admite cadena estática o variable tipada C; tipos no carácter (excepto NIL literal) se rechazan. El valor inicial del adaptador nativo es DBFNTX. No mueve el cursor, no modifica el driver de un área ya abierta, y conserva el default al cerrar áreas.
- `USE "archivo.dbf" VIA "DBFCDX" NEW READONLY` o `VIA "DBFNTX"`: VIA literal, no macroexpresión. Sin VIA, USE toma el default. Se conserva extensión automática y alias inferido por la sintaxis existente.
- `dbUseArea(lNew,cRDD,cFile[,cAlias[,lShared[,lReadOnly]]])`: permite omisiones por NIL, incluida la sintaxis con argumentos vacíos. lNew/lShared/lReadOnly siguen exigiendo literales lógicos; NIL y flags omitidas equivalen a .F. cRDD NIL, vacío u omitido en su posición selecciona el default; un driver explícito de una variable tipada debe ser uno de DBFNTX/DBFCDX o vacío. cAlias NIL, omitido o cadena vacía deriva el alias en el runtime (nombre base sin extensión). cFile sigue requiriendo una ruta tipada y el adaptador nativo directo no agrega extensiones. El retorno lógico anterior de HarbourRust se conserva.
- Los nombres de driver explícitos no registrados en un `dbUseArea` se rechazan al compilar (literal) o antes de abrir la tabla (cadena calculada). La diferencia con los setters es deliberada: no abrir con un driver inesperado.

Referencias de contrato público (no se copió código de Harbour):
- https://harbour.github.io/ng/c53g01c/ng90d84.html (RDDSETDEFAULT, nombre previo y efecto en USE)
- https://harbour.github.io/doc/harbour.html (dbSetDriver, nombre de driver y disponibilidad)

## Internals

- `runtime/hrdbf_drivers.h`: identificadores de driver reutilizados entre adaptadores.
- `runtime/hrdbf_app.c`: añade estado de default independiente de áreas y dos entradas de ABI internas adicionales, `hrdbf_app_rdddefault` / `hrdbf_app_driver_mode`. ABI previa de `hrdbf_app_open` sin cambio de aridad; modo 0/1 sigue siendo NTX/CDX, modo 2 consulta default. Las cadenas se liberan según propiedad de los temporales del compilador.
- `runtime/hrharbour_rdd.c`: registra RDDSETDEFAULT; consulta/establece vía VM (DBSETDRIVER usa la misma semántica). `hrdbf_app_open6` conserva flags previos; bit 4 adicional transmite NIL en el parámetro driver. No certifica SDK real, estático ni DLL.
- `src/cg_dbf_result.rs`: emisión común de apertura; evalúa una sola vez los argumentos tipados, conserva filename/alias en pila y sólo pone el alias en el búfer nativo justo antes del open.
- `src/type_expr_call_dbfresult.rs` y `src/dbf_result_dispatch.rs`: validación y retorno StrOwn. `src/parse_stmt_break_begin_try_field_use.rs`: cláusula VIA y USE sin driver fijo.
- `runtime/hrdbf_embedded_windows.c` y `tests/generate_windows_asm.py`: wrappers de las dos nuevas entradas y marcador `HRDBF_B16C_DEFAULT_DRIVER`. Cuando se usa el nuevo default/driver variable con un ASM Windows anterior, el compilador exige regeneración antes de generar programa.

## Pruebas

- `check_b16c_drivers.py` usa 4 DBFs sintéticos: getters/setters, propiedad de la cadena anterior, contexto libre/abierto/cerrado, NTX/CDX en distintas áreas, VIA, default cambiante, variable/alias, flags opcionales, tipos inválidos y preservación de bytes DBF.
- `check_b16c_drivers_rdd_mock.py` verifica llamada VM RDDSETDEFAULT, NIL omitido en DBUSEAREA, flags explícitos y liberación de items. No ejecuta Harbour real.
- Auditoría de registro de símbolos y build Linux release, con evidencia de esta parte aislada en `docs/evidence/DBF-V0046-B16C-DRIVERS`. El gate final acumulado debe ejecutarse después de fusionar la otra parte B16C.

Windows (después de aplicar incrementos, regenerar antes de Cargo):

```powershell
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM DBF' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_b16c_drivers.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error B16C drivers' }
```

Limitaciones: no se modifica DBFCREATE nativo ni los contratos DBT/FPT de creación. En particular, no se afirma que un cambio de default seleccione dinámicamente el formato de memo al crear un DBF sin driver explícito. Tampoco se implementan los parámetros de apertura inmediata de DBCREATE, driver no registrado, flags dinámicas, alias dinámico implícito en expresiones con alias estático ni configuración SET EXCLUSIVE. La primera validación Windows de las entradas nuevas sigue pendiente de generación y ejecución en Windows real.
