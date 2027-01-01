# B08 parciales02 fix01 — reapertura de TAG compuesto

Aplicar sobre V0010 con los incrementales anteriores y parciales02 instalados.
El fallo observado en Windows ("DBF index seek requires an open index") se
produce en la última búsqueda de advanced_orders.prg: se reabre compound.dbf
sin seleccionar el orden controlador. El CDX estructural se abre de forma
automática, pero la navegación empieza en orden físico, como en las
regresiones B06D. Seleccionar OrdSetFocus("COMPOSITE") antes de dbSeek.
No se modifica el motor, compilador, ABI, clases ni ensamblador.

La prueba C ahora verifica la reapertura de un único TAG en modo lectura,
el orden físico inicial, la selección del orden y que la clave modificada
existe y la anterior no existe; después verifica nuevamente dos TAG.
La prueba Windows conserva todas las expectativas de salida y ahora muestra
stdout y stderr si un ejecutable falla.

Validación local Linux: check_advanced_orders.py (NTX profundidad 3),
check_multi_orders.py, check_cdx_legacy.py, check_createindex_native.py,
check_shared_lock.py (incluidos DBT y FPT): todos PASS.
Pendiente: ejecutar el gate PRG de Windows con el compilador ya construido
para parciales02. No requiere regenerar ASM ni recompilar hbc.

PowerShell (desde la raíz del proyecto):
```powershell
Expand-Archive -Path "$env:USERPROFILE\Downloads\HarbourRust_V0010_B08_parciales02_fix01.zip" -DestinationPath (Get-Location).Path -Force
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_b07_b09_windows.py --compiler $hbc --harbour C:\hb30 --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw "Fallo gate B01/B07/B08/B09" }
```
Meta: 6/6 casos Windows (dynamic_structure, multi_orders, advanced_orders
y shared_lock en native/static/dll). No equivale a certificar todas las
funcionalidades pendientes de los bloques.
