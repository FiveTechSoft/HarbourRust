# B16B6 parcial — OrdSkipUnique

Añade `OrdSkipUnique([nDirection])` al compilador y runtime. Omisión equivale a
+1; el signo positivo/negativo selecciona el grupo de clave siguiente/anterior
en el orden controlador (no es un conteo de registros). Sólo se acepta entero,
cero devuelve falso sin movimiento. Sin orden activo o sin tabla, el perfil
nativo devuelve falso sin mover el cursor. En los bordes, reutiliza BOF/EOF
de la navegación normal. No cambia índice, bytes del DBF ni foco.
Busca por comparación de las imágenes codificadas de las claves, sin construir
otro índice; cruza duplicados y reutiliza scopes, filtro, SET DELETED, huecos
de FOR/UNIQUE y relación existentes. Respeta DESC de la orden activa.
`TDBFTable:SkipUnique(nDirection)` usa la misma API y conserva el área original;
si se omite dirección, usa +1.

El puente Harbour registra y llama a ORDSKIPUNIQUE con +1/-1, sin copiar su
implementación. El resultado se obtiene de la VM. Las variantes sin orden,
borde y representación de duplicado necesitan contraste con un oráculo real.
Referencia: https://harbour.github.io/doc/clc53.html#ordskipunique

La dirección dinámica mediante argumento está disponible; no se añadió el setter
de OrdDescend ni se implementaron OrdCondSet, OrdDestroy, DELETE TAG.

## Pruebas aisladas Linux

- Release con `RUSTFLAGS=-A long_running_const_eval` por el comprobador LF
  preexistente; 57.21s, 9 warnings históricos. ASM Linux regenerado.
- `check_b16b6_skipunique.py`: PASS NTX y CDX para claves C/N, ascendente y
  descendente, grupos duplicados, scope, filtro por bloque, EOF/BOF, índice
  UNIQUE con registro no presente, argumento dirección variable, tipos/aridad
  inválidos y restauración de área en la clase. Archivos iguales byte a byte
  tras ejecución de lectura.
- `check_b12a_rdd_mock.py`: PASS, prueba de forwarding de signo normalizado,
  cero no llama a VM, liberación de ambos items. Auditoría 63/63 símbolos.
- Windows real, enlaces Harbour DLL/estático y oracle pendientes. Regenerar
  ASM Windows antes de cargo. Pruebas Linux usan --external-as porque el
  ensamblador interno de esta base presenta limitación previa.

```powershell
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM DBF' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_b16b6_skipunique.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error B16B6' }
```
