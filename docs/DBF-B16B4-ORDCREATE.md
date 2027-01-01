# B16B4 — creación explícita de órdenes y tags

Base: respaldo V0042 aportado por Benjamín, que ya incluye las fuentes B16B1-B16B3.
No se vuelven a aplicar los ZIP B16B1–B16B3.

- `OrdCreate(cBag,cTag,cKeyExpr)` admite tres expresiones string tipadas (incluidas variables y valores temporales). Retorna NIL en el perfil nativo, conservando el contrato existente del puente. Reutiliza la ABI anterior del puente Harbour (seis palabras puntero/longitud) y el motor de INDEX ON.
- DBFNTX: nombre de bolsa obligatorio; tag vacío o igual al nombre base, una sola orden por NTX. La nueva forma usa creación exclusiva de archivo (O_EXCL/CREATE_NEW); no trunca índices existentes. La semántica anterior de INDEX ON se mantiene.
- DBFCDX: tag explícito identificador de 1–10 caracteres, sin distinguir mayúsculas; bolsa vacía significa estructural. Admite TAG adicionales en una bolsa independiente previamente abierta en el área exclusiva; reutiliza el constructor existente que valida la imagen antes de adoptarla. Los scopes permanecen asociados a su etiqueta. Rechaza reemplazar un TAG existente o modificar bolsas no abiertas; se exige nombre de bolsa independiente distinto al stem del DBF.
- Conserva restricciones existentes de formatos, tamaño, expresiones de clave soportadas y exclusividad de escritura. La primera CDX estructural se sigue creando antes de abrir otras bolsas. La publicación del CDX al cerrar usa el mecanismo existente (no se afirma atomicidad en fallos de sistema).
- `TDBFTable:CreateTag(cFile,cTag,cKey)` conserva clase y propiedad de área; exige tabla propia abierta en escritura y restaura el área del llamador. No duplica implementación en aplicaciones.
- En modo Harbour externo, se mantiene la llamada existente a la VM con tres cadenas y se admiten ahora cadenas tipadas no literales. No se cambia el código del runtime Harbour ni se afirma equivalencia con el oráculo.
- Fuera de alcance: OrdCondSet, OrdDestroy/DELETE TAG, redefinición, codeblock de clave y quinto argumento UNIQUE de OrdCreate, interacción concurrente de escritores, tags arbitrarios y otros perfiles RDD. Continúan disponibles las formas declarativas INDEX ON FOR/UNIQUE/DESCENDING ya implementadas.

## Verificación aislada Linux x86-64

Compilación release con GCC 14.2 (regeneración ASM) y Rust; se necesitó
`RUSTFLAGS=-A long_running_const_eval` con la versión de Rust disponible por
el comprobador existente de LF en blobs largos. Prueba de foco
`check_b16b4_ordcreate.py` PASS, con bytes sintéticos de DBF, NTX y CDX;
se comprobaron creación, reapertura, inserción de nuevos tags, preservación
de scopes, restauración de área, rechazo de duplicados o argumentos inválidos,
archivo NTX no truncado y bytes idénticos tras lectura y rechazos.
Regresiones B16B1, B16B2 y B16B3 PASS en esta compilación aislada.
Linux requiere `--external-as` por limitación previa del ensamblador interno.
No se ejecutó Windows PE ni Harbour real en este incremento; queda validación
y aceptación del propietario.

## Validación Windows

Regenerar ASM nativo antes de compilar. Desde la raíz, tras instalar el
incremento correspondiente:
```powershell
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM DBF' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_b16b4_ordcreate.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error B16B4' }
```
