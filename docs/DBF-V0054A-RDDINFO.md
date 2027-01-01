# HarbourRust V0054A — consultas DBF y RDD
Base física HarbourRust_V0046.zip (V0053 fix01 acumulada). La evidencia
incluida en la base registra 17 PASS, 0 FAIL, 2 SKIP Windows.
Se revisó también HarbourBuilder-main/source/core/classes.prg y la copia
vendor/harbourbuilder/source/core/classes.prg: TDBFTable hereda TDatabase.
La clase adaptada gui/dbftable.prg conserva esa herencia. No se crean clases.
El inventario B16A registraba las tres funciones como rechazadas.

## Contrato
- Dbf(): alias actual (compatibilidad Clipper/Harbour), igual a Alias().
  Cadena vacía si no hay tabla abierta. Copia propia; no devuelve ruta.
- DbDriver(): extensión de compatibilidad HarbourRust, equivalente a RddName()
  (no confundir con RddSetDefault()). Cadena vacía con área vacía.
  No se ha localizado DbDriver() como función estándar del Harbour de referencia.
- RddInfo(nInfo [, NIL [, cRDD]]): consulta de nivel RDD independiente del
  área activa, incluso sin tabla abierta. Devuelve escalar lógico/cadena.
  Driver explícito DBFNTX/DBFCDX (sin distinguir mayúsculas); NIL, omitido o
  cadena vacía usa el RDD predeterminado. No altera el driver predeterminado.
  El subconjunto admite sólo los siguientes selectores de dbinfo.ch:

| Selector | ID | Resultado nativo |
| --- | --- | --- |
| RDDI_ISDBF | 1 | .T. |
| RDDI_TABLEEXT | 5 | ".dbf" |
| RDDI_ORDBAGEXT | 7 | ".ntx" o ".cdx" |
| RDDI_LOCAL | 10 | .T. |
| RDDI_REMOTE | 11 | .F. |
| RDDI_LARGEFILE | 15 | .F. (sin soporte DBF >= 4 GiB) |

Selectores no implementados o driver inválido: diagnóstico y salida no cero.
Setters, argumento de conexión, otros RDD, tipos no admitidos: rechazados.
No se simulan capacidades desconocidas. Dbf() y DbDriver() reutilizan
respectivamente los ABI existentes de Alias y RddName, inclusive para el
adaptador Harbour externo; éste no se ha ejecutado. RddInfo no está disponible
con --harbour-rdd en este incremento (rechazo explícito). No se certifica
equivalencia integral Harbour real. Referencias de semántica:
https://github.com/harbour/core/blob/master/include/dbinfo.ch
https://github-wiki-see.page/m/Petewg/harbour-core/wiki/db

## Clase TDBFTable
Activar con -DHR_DBF_RDDINFO junto a la configuración DBF existente.
oTable:Dbf(), oTable:DbDriver(), oTable:RddInfo(nSelector) consultan el área
vinculada, no propiedades potencialmente desactualizadas. Se restaura
el área del llamador. Sin vínculo válido: cadenas vacías y NIL respectivamente.
El método usa el RDD real de la tabla, no el global. Conserva métodos y
propiedades preexistentes, no modifica los PRG de aplicaciones.

## ABI
Nuevo hrdbf_app_rddinfo (selector, modo de driver, callback de copia);
retorno hrv_cell, como relmeta. Puente Win64 usa retorno oculto de struct,
sombra 32 bytes y puente de copia existente. Generador verifica los labels
del nuevo cuerpo además de los 81 anteriores. Marcador V0054A impide usar
RddInfo con ASM Win64 anterior. Se entrega ASM Linux y receta regenerados;
el ASM de Windows se debe regenerar localmente con MinGW.

## Pruebas realizadas
- Linux x86-64 cargo build --release: PASS, 9 warnings preexistentes.
  Rust 1.101.0 (toolchain HerramientasSolecito), GCC 14.2.
  RUSTFLAGS="-A long_running_const_eval" como en incrementos previos.
- V0054A PRG y clase: PASS, áreas diferentes, cambio de RDD predeterminado,
  área cerrada, alias personalizado, copia independiente, rechazo de tipos,
  selector y driver inválidos, DBF sintéticos byte a byte intactos.
- PRG directo ELF sin --external-as: compilación y ejecución PASS.
- Puente nuevo GCC ms_abi: PASS (simulador, no PE64).
- Gate acumulado: 27 PASS, 0 FAIL, 2 SKIP (Harbour oracle/bridge sin SDK).
  La matriz B15F incluye simulación GUI Linux, no GUI Windows real.
  Reporte resumido adjunto en docs/evidence/DBF-V0054A/.
- Windows real, Android, macOS y SDK Harbour: no ejecutados. No se tocaron
  Android, File I/O, login, web ni módulos GUI ajenos a TDBFTable.
  Pendiente aprobación de Benjamín.

## PowerShell (sobre respaldo acumulado V0046)
```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0054A_RDDInfo_incremental.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM DBF' }
python .\tests\dbf-v0008\check_v0054a_win_abi.py --asm
if ($LASTEXITCODE -ne 0) { throw 'Error ABI V0054A' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_v0054a_rddinfo.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error V0054A' }
$report = ".\tests\reports\V0054A-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
if ($LASTEXITCODE -ne 0) { throw 'Regresion DBF' }
```
