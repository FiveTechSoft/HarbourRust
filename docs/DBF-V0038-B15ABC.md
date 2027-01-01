# HarbourRust V0038 — B15A/B15B/B15C integrados

Base: respaldo V0033 (que contenía V0036 + Android Login) + incrementos
B14D6 diagnostico01 y fix01. Benjamín aprobó B14D6 sin trazas, B14D7
y B14D8 combinado nativo Windows (1,000,000 filas, 0.056 s).
El nombre V0038 identifica el nuevo incremento después del respaldo
V0037 propuesto. No se sustituye el respaldo completo.

## Activación
Activar sobre las banderas B14D8 y sus dependencias:
- HR_DBF_DATASOURCE_VIRTUAL_EDIT: B15A edición de celda virtual.
- HR_DBF_DATASOURCE_VIRTUAL_CRUD: B15B operaciones de registro virtual.
- HR_DBF_DATASOURCE_VIRTUAL_QUERY: B15C búsqueda, filtro y orden.

Sin estas banderas se conserva el perfil anterior, incluido B14D8.
Las mejoras reutilizan las clases TDataSource, TDBFTable, TBrowse y
TDBGrid. El backend nativo y Android no se alteran salvo que un cambio
expresamente documentado lo requiera.

## Prueba integral
check_b15abc_combined.py usa sólo DBFs temporales. En una misma fuente
ligada a Browse/Grid virtuales, comprueba búsqueda indexada, filtro,
edición del registro correcto, limpieza de filtro, borrado lógico y
recuperación, alta, edición, sincronización y persistencia. Comprueba
también que el DBF de otra área no fue alterado y restaura el área.
La compilación PE64 no equivale a ejecución nativa de Windows.

## Alcance y límites
- B15A: edición de las celdas seleccionadas por ordinal visible; no
  transforma ordinal en RecNo sin validación. Usa el mismo modal y sello
  de datos existentes. El gate Linux cubre C/N/L; F/D/M reutilizan D7,
  pero se requieren pruebas nativas adicionales para esos tipos virtuales.
- B15B: altas blancas inmediatas, guardado de controles ligados C/L,
  baja lógica y recuperación. No incluye PACK, rollback ni un gestor
  nuevo de multiusuario. Si el filtro oculta un alta en blanco, ajustar
  visibilidad antes de guardarla desde la vista.
- B15C: búsqueda de prefijo con índice de carácter existente; filtro
  simple (un criterio por vez) C/N/L, no expresión libre, sin búsqueda
  arbitraria por subcadena. C tiene límite ASCII imprimible de 60 bytes,
  N precisión acotada; no hay filtros de ADO/arrays en este perfil.
  El índice/orden se elige por número, no automáticamente por cabecera.
- No se promete latencia constante al recorrer filtros/scopes o
  cuando cambia visibilidad. No se altera el formato DBF o ABI.
- Se conservan pendientes B15D (auditoría multiusuario), B15E (reciclado
  de recursos GUI) y B15F (validaciones completas en otras plataformas).

## Validaciones locales sobre la integración
PASS: Linux DBF/NTX real B15A (GUI simulada), B15B (GUI simulada), B15C
consola; B14D3/D7/D8 Linux, V0027 Linux (A1, B13, B14B, B14C1 usando el
perfil GNU as/ld existente); mocks Win64 modal/doble clic y owner-data.
PASS: B15A (ambos gates) y B15B PE64 con perfil D5/D6/D7; B15C GUI PE64;
B15ABC combinado PE64 con todas las banderas; B14D8 PE64 acumulado.
El ensamblador interno Linux mantiene la limitación preexistente
punpcklqdq de B14C1; por eso usamos el gate V0027 con GNU as/ld.
Ejecución nativa Windows de los tres bloques y del combinado: pendiente.
No se declara aprobación hasta correr en el Windows de Benjamín.

## PowerShell desde la raíz del proyecto
```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0038_B15ABC_incremental.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_b15a_virtual_edit.py --compiler $hbc --mingw-bin C:\mingw64\bin --all-features
python -u .\tests\dbf-v0008\check_b15b_virtual_crud.py --compiler $hbc --mingw-bin C:\mingw64\bin --all-features
python -u .\tests\dbf-v0008\check_b15c_virtual_query.py --compiler $hbc --mingw-bin C:\mingw64\bin
python -u .\tests\dbf-v0008\check_b15c_virtual_query.py --compiler $hbc --mingw-bin C:\mingw64\bin --gui
python -u .\tests\dbf-v0008\check_b15abc_combined.py --compiler $hbc --mingw-bin C:\mingw64\bin
python -u .\tests\dbf-v0008\check_b14d8_virtual_views.py --compiler $hbc --mingw-bin C:\mingw64\bin --all-features
```

No es necesario reconstruir HBC si ya se construyó el HBC de V0036
aprobado, porque este incremento sólo cambia clases PRG, comandos CH,
pruebas y documentación. Cada gate recompila su programa de prueba.
