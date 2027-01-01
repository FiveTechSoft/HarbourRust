# V0052A — OrdCondSet, OrdKeyAdd, OrdKeyDel (perfil nativo parcial)
Base: V0051_fix01 validada por Benjamín en Windows (13 PASS, 0 FAIL, 2 SKIP).
Este ZIP contiene únicamente archivos nuevos o modificados sobre esa base.

## Contrato
- OrdCondSet([cFor],NIL,[.T.],NIL,NIL,NIL,NIL,NIL,NIL,NIL,[lDesc],
  [NIL o .T.],NIL,[lCustom]) devuelve lógico. Valida el FOR textual con
  el compilador de predicados existente, guarda una copia por área y aplica
  la condición al siguiente OrdCreate de tres cadenas. Se consume una sola
  vez; OrdCondSet() limpia las opciones; cerrar/reabrir limpia el estado.
  No se admiten bloques, WHILE, NEXT/RECORD, evaluación periódica,
  restricciones de scope, filtros activos ni opciones avanzadas. Las
  opciones no implementadas se rechazan, no se simulan.
- lCustom=.T. crea un TAG CDX estructural vacío. Perfil nativo experimental
  (bit 0x04 en el descriptor de TAG); sin FOR ni UNIQUE. No se afirma
  interoperabilidad del formato custom con Harbour externo / FoxPro.
- OrdKeyAdd([xOrder],NIL,NIL) y OrdKeyDel([xOrder],NIL,NIL) actúan sobre
  la clave calculada por la expresión del TAG para el registro físico actual.
  Selector omitido, NIL o cero: controladora; entero/nombre: orden existente.
  Solo TAG custom estructural, área exclusiva de escritura y registro válido.
  Claves arbitrarias, múltiples claves por registro, selección explícita
  de bolsa, NTX custom y ejecución por RDD externo no implementados.
  Duplicado, inexistente o perfil incorrecto: .F. sin cambio.
- Se reconstruye una imagen prospectiva de la bolsa preservando todas las
  claves de otros TAG y validando sus árboles antes de adoptar memoria.
  La lectura valida cada clave contra el registro, permite ausencias solo
  para TAG custom y conserva la pertenencia al reabrir. Mantiene el cursor.
- Seguridad: para evitar claves obsoletas, se bloquea FIELDPUT, REPLACE,
  APPEND, DELETE, RECALL, PACK, ZAP, REINDEX cuando hay TAG custom adjunto.
  Por esta razón se limita la creación a CDX estructural, que se autoabre.
  La escritura de índices reutiliza el flush existente: NO es atómica
  ante fallo de E/S/corte de energía. Probar sobre copias, no producción.
- TDBFTable incorpora SetOrderConditions(cFor,lDescending,lCustom),
  AddOrderKey(), DeleteOrderKey() con -DHR_DBF_CUSTOM_ORDERS y restauración
  del área. La aplicación no necesita manipular C ni estructuras de índices.

## Ejemplo
```harbour
dbUseArea(.T.,"DBFCDX","copia.dbf","T",.F.,.F.)
OrdCondSet(NIL,NIL,.T.,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,NIL,.T.)
OrdCreate("","MANUAL","KEY")
dbGoto(2)
? OrdKeyAdd()
? OrdKeyDel()
dbCloseAll()
```

Referencia de API consultada (no se copió implementación externa):
https://harbour.github.io/doc/clc53.html
https://www.hamor.ro/distr_ext/Doc/xHb/xHarbour%20Language%20Reference/Functions/Ordcondset_f.en.html
https://www.hamor.ro/distr_ext/Doc/xHb/xHarbour%20Language%20Reference/Functions/Ordkeydel_f.en.html

## Windows
Regenerar blob Win64 antes de Cargo; no se distribuye blob Windows viejo.
```powershell
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_v0052_custom.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error V0052A' }
$report = ".\tests\reports\V0052A-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
```

## Evidencia
Linux x86-64: Cargo release PASS, 9 advertencias anteriores. Blob Linux
regenerado, hashes de fuentes y ASM verificados. Gate acumulado:
22 PASS, 0 FAIL, 2 SKIP (Harbour oracle y puente Harbour real).
El nuevo gate usa GNU assembler en Linux; prueba mínima separada
OrdCondSet/OrdKeyAdd/OrdKeyDel con ensamblador interno también PASS.
Windows nativo, Harbour real, fallos de IO y aprobación del propietario
pendientes. No se declara cerrado todo el contrato de estas funciones.
