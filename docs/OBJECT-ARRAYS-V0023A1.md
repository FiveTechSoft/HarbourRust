# V0023A1 — integración inicial en el compilador

Base: acumulado V0022 B14B + V0023A0 + A0 FIX01. El usuario confirmó PASS
del arnés A0 nativo MinGW. A1 integra las tres primitivas A0 sin alterar
su ASM ni la ABI de objetos.

## Alcance

- Ty::DArrObj(ci), dos palabras (ptr,len), propietario único.
- Inferencia por la primera inserción AAdd de un objeto tipado desde
  LOCAL a := {} en el cuerpo principal de una función; Len antes de fijar
  tipo. Elementos de una misma clase inferida.
- AAdd conserva una referencia del objeto, sea prestado o temporal.
- Índice entero base uno con retorno retenido; fuera de rango usa el
  error nativo. Lectura en inicialización/asignación local, AAdd o
  receptor de un mensaje.
- Layout y generación de código mantienen la clase de limpieza 11:
  al terminar la función se liberan referencias y buffer.
- Se emite el runtime A0 solo si el programa genera sus llamadas.

A1 no incluye escape del array (alias, argumento, retorno, referencia,
codeblock), reasignación, mutación de casillas, arrays anidados,
FOR EACH, DATA/STATIC, ni mezcla de clases o valores. La primera
inserción no puede fijar el tipo dentro de una rama o bucle. No incluye
TRY/BREAK, threads, macros, LLVM, Mach-O o ARM. Acceso directo a miembros
tiene un gate adicional opcional hasta ser comprobado. No cambia PRG
de biblioteca ni propone workarounds en aplicaciones.

## Pruebas

Linux x86-64: las dos variantes ASM A0 siguen pasando. El gate Python
A1 se validó sintácticamente y su flujo se probó con salidas simuladas
(no equivale a ejecutar HarbourRust). En este entorno no hay Cargo/rustc
ni MinGW. **A1 está pendiente de compilar y ejecutar nativamente, así
como de las regresiones generales.**

Windows (PowerShell, desde la raíz acumulada):

```powershell
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Compilacion A1' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\object-array-native\check_a1.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Gate A1' }
python -u .\tests\object-array-native\check_a1.py --compiler $hbc --mingw-bin C:\mingw64\bin --direct-members
```

Gate: tres positivos, dos errores de límites nativos, siete rechazos
de compilación; gate opcional agrega prueba de miembros directos.
No se regenera ASM DBF porque no cambia su runtime. Después ejecutar
gates B14A/B14B, B13 y VMYSL. A2/A3 deberán abordar alias, propiedad
compartida, FOR EACH y DATA antes de integrar en TDataSource.

## FIX01 — arnés de límites

Validación Windows informada por el usuario: compilación release exitosa,
PASS a1_locals.prg, a1_repeat.prg y a1_scalar_regression.prg.
bounds_0 produjo el diagnóstico correcto en stdout, código 1 y una
traza Callstack. El arnés anterior esperaba una única línea. FIX01
acepta la traza nativa opcional sin relajar el diagnóstico, código
de salida ni ausencia de stderr. Se probaron nueve casos del verificador
en Python (incluida la traza copiada del informe Windows y errores
simulados). No cambia el compilador ni requiere recompilar hbc.
Pendientes: ejecutar los dos límites, siete rechazos y miembros directos,
además de las regresiones generales.
