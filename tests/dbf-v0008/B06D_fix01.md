# V0008 B06D fix01 — Registro de símbolos del RDD estático

## Evidencia del usuario

Windows B06D: 24/25 casos correctos. El caso
classes_table_readstructcdx en modo static devolvió código 1:
"hbc: harbour-rdd symbol not linked". Los modos nativo (9/9) y DLL (8/8)
pasaron completos. El modo estático creó el CDX estructural con éxito.

## Causa y corrección

El programa que falló llama a dbSetOrder(1). El puente ya implementa
hrdbf_app_ordselect con hr_doC("DBSETORDER",...), pero DBSETORDER no
aparecía ni en HB_FUNC_EXTERN ni en la tabla hr_hb_symbols.
Por eso no estaba garantizado su enlace/registro en la VM estática.
El audit detectó también FCOUNT como llamada literal sin registro
explícito. Se agregan declaración y registro de ambas funciones.
El mensaje de error de una función ausente indica su nombre.
No se altera el programa de prueba, la clase, el motor nativo o sus datos.

## Validación local

check_rdd_symbols.py comprueba todas las llamadas literales a Harbour
por hr_doC/hr_do0/hr_bool0/hr_num0 contra declaraciones y tabla.
Fuente anterior: faltaban DBSETORDER y FCOUNT.
Fuente corregida: PASS 30/30 llamadas declaradas y registradas.
Python py_compile correcto. Pendiente reconstruir y ejecutar Windows;
no se dispone aquí de Cargo ni Harbour/MinGW.

## Windows (aplicar sobre B06D)

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
& {
    python .\tests\dbf-v0008\check_rdd_symbols.py
    if ($LASTEXITCODE -ne 0) { throw "Error en registro RDD" }
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw "Error de compilacion" }
    $hbc = (Resolve-Path .\target\release\hbc.exe).Path
    python -u .\tests\dbf-v0008\check_classes_rdd.py --compiler $hbc --harbour C:\hb30 --mingw-bin C:\mingw64\bin
    if ($LASTEXITCODE -ne 0) { throw "Error en pruebas de clases" }
}
```

No es necesario regenerar el ensamblador: el puente C del RDD externo
se incluye en el binario hbc durante cargo build y se compila al
enlazar el PRG. Esperado 25/25. No declarar aprobado antes del log real.
