# HarbourRust V0057–V0059 — transferencia y organización de DBF

Base aceptada por el propietario: V0056B, Windows 31 PASS / 0 FAIL / 2 SKIP.
Aplicar el ZIP de integración sobre V0056B (incluye fix01 de evaluación
constante). No instalar el checkpoint de fuentes ni parches separados:
los bloques comparten componentes y ensamblador.

## Cambios
- V0057: FIELDS, FOR, WHILE, NEXT, RECORD, REST en COPY TO y APPEND FROM
  DELIMITED/SDF nativos. FIELDS literal, predicados sin capturas,
  NEXT/RECORD/REST exclusivos. Validación de todo el texto antes de
  publicar; no se añaden cláusulas a transferencias DBF físicas.
- V0058A/B: snapshot/estructura física y APPEND FROM de DBF compatibles
  con memo DBT/FPT de texto, compañeros creados exclusivamente, punteros
  remapeados al importar. Importación DBF con mantenimiento de NTX/CDX
  adjuntos (no custom). CSV/SDF hacia destino memo/indexado sigue
  rechazado. Sin WAL ni atomicidad multarchivo: respaldo previo obligatorio.
- V0059: SORT TO ... ON con varias claves, /A, /D, /C; TOTAL TO ... ON ...
  FIELDS con suma decimal exacta, clave literal y grupos consecutivos.
  TDBFTable:SortTo/TotalTo bajo HR_DBF_SORTTOTAL. Sin memo, cláusulas
  adicionales en SORT/TOTAL ni colación internacional.
- Fix01: control acotado de evaluación constante de ASM grande, sin
  desactivar el assert CRLF ni otros controles del compilador.

Se reutilizan runtime DBF, vistas, validadores, encoders y clases existentes.
Se preserva ABI anterior, se añaden entradas V0057/V0059, y no se
modifican los PRG de aplicaciones aprobadas.

## Validación Windows
```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0057_V0059_DBF_incremental.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
$report = ".\tests\reports\V0059-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
if ($LASTEXITCODE -ne 0) { throw 'Regresion DBF' }
```

## Alcance
Linux/Win64 x86-64 nativo dentro de los perfiles delimitados; sin
certificación Harbour externo, Android o macOS. La ejecución Windows
física y aprobación del propietario siguen pendientes.

## Evidencia integrada Linux
Cargo release sin RUSTFLAGS: PASS (9 warnings previos).
Matriz acumulada: 44 PASS, 0 FAIL, 2 SKIP (Harbour externo/oracle).
Los tres gates PRG nuevos PASS; ELF directo PASS; pruebas de C ABI de memo DBT/FPT y SORT/TOTAL con ASM combinado PASS; mocks ABI Win64 V0057/V0059 PASS.
Windows físico pendiente. Ver docs/evidence/DBF-V0057-V0059/.
