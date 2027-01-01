# HarbourRust GUI V0005 — Browse y reportes nativos Win64

Aplicar encima de V0004 (incluye las tres correcciones de sus ejemplos
comprobadas en Windows: ValType/Len, FieldPut(Int(...)), LastRec).
El ZIP lleva solo archivos modificados/nuevos, sin ejecutables.

## Nuevas API del motor

| Función | Comportamiento |
| --- | --- |
| HrGuiBrowseSelect(h, row) | Seleccionar/focalizar fila base cero y traerla a la vista; -1 deselecciona. |
| HrGuiBrowseStyle(h, grid, fullRow) | Rejilla y selección de fila completa, dos lógicos independientes. |
| HrGuiBrowseColors(h, text, bg) | Colores Win32 COLORREF 0x00BBGGRR, globales del control. |
| HrGuiBrowseSetHeader(h, col, title) | Cambia el título de columna base cero. |
| HrGuiBrowseGetHeader(h, col) | Devuelve el título real del ListView. |
| HrGuiPrintReport(title, text, rowsPerPage) | Reporte de texto separado por CRLF, LF o CR. |
| HrGuiPrintBrowse(h, title, rowsPerPage) | Reporte de tabla leyendo el ListView nativo, con título y encabezados repetidos. |

La impresión usa PrintDlgW, GetDeviceCaps, GetTextMetricsW, StartDocW,
StartPage, DrawTextW, EndPage, EndDoc, AbortDoc y DeleteDC. El usuario elige
impresora; no se imprime automáticamente. La altura de línea se calcula
con las métricas reales de la impresora, margen de media pulgada desde
el área imprimible. La tabla usa anchos proporcionales a las columnas
visibles (deben tener ancho positivo) y alineación según su formato nativo.
Las líneas largas se eliden, no se ajustan en varias líneas.
El parámetro rowsPerPage=0 usa el máximo calculado; un parámetro 1..1000
limita la cantidad sin exceder ese máximo. Cada página repite título y, en
tablas, los encabezados. Termina con .T. al finalizar el trabajo, .F. si
se cancela el diálogo y NIL en error (consultar HrGuiError).
Se liberan los handles nativos y se aborta el trabajo si una operación GDI
falla antes de terminarlo. No hay más de una operación de este motor
simultánea. No es garantía de salida física de papel.

Límites: texto de hasta 4095 unidades UTF16, título no vacío de hasta 127,
hasta 128 columnas, 10000 filas, sin diseñador de bandas, pie de página,
subtotales, imágenes en impresión ni exportación PDF propia. Si está
instalada una impresora PDF se puede elegir manualmente en el diálogo.

## Adaptadores PRG

gui/dbbrowse.prg: HrDbBrowseLoad(h) llena un Browse con los campos C/L
del área DBF activa; requiere columnas ya creadas en el orden de los
campos, convierte L a Si/No, no escribe el DBF y restaura RecNo.
Devuelve número de filas o -1 si falla, y limpia una carga parcial.
No garantiza restaurar otros estados de navegación (Bof/Found, etc.).
Es un refresco explícito, no un enlace vivo automático ni soporte SQL.

gui/reportclasses.prg: adaptadores de clase originales TPrinter y TReport
para las nuevas llamadas. Son opcionales y experimentales; no replican
toda la interfaz de HarbourBuilder ni tienen compilación real verificada.

## Corrección de RecCount PE64

El blob DBF Windows no exporta hrdbf_app_reccount. En el codegen PE64
nativo se consulta hrdbf_app_used antes de hrdbf_app_lastrec. Sin área
abierta retorna 0, como el runtime Linux, y no cambia el puntero del
registro. Los demás destinos no se modifican.

## Prueba en Windows

Desde HarbourRust-main:
```powershell
cargo build --release
.\target\release\hbc.exe .\tests\gui-native\reccount_v5.prg reccount_v5.exe
.\reccount_v5.exe

.\target\release\hbc.exe .\tests\gui-native\reports_v5.prg reportes_v5.exe --with=gui/dbbrowse.prg
.\reportes_v5.exe
Get-Item .\reportes_v5.exe | Select-Object Name, Length
```

RecCount: esperar cerrado=0, abierto=3, cerrado=0.
Reportes V5: esperar 3 filas cargadas, 3 registros, encabezado
"Descripcion del producto", fila seleccionada 0 y GUI error 0.
Seleccionar una fila, cambiar texto y pulsar Aplicar; la edición afecta
solo a la tabla de pantalla, el DBF se abre de solo lectura.
Al pulsar Imprimir tabla, elegir una impresora de prueba (o PDF) y esperar
dos páginas con título y encabezados repetidos (2 filas + 1 fila).
Imprimir texto: dos páginas de prueba (2 líneas + 1 línea).

## Validación y pendientes reales

- Regeneración de src/hrgui_win.s.
- tests/gui-native/run_mock.sh: aprobado con GCC en Linux, simulando ABI
  Win64. Pasan V1-V4 y los nuevos casos: encabezado, selección válida e
  inválida, deselección, colores, estilos, dos páginas de tabla y texto,
  ancho proporcional, alineación, cancelación, fallo de dibujo, aborto,
  recuperación del motor y liberación de handles.
- 140 entradas de API con etiquetas nativas presentes.
- No hay rustc/cargo disponible en este entorno. El ensamblador interno
  PE64 de hbc, compilación PRG/clases, RecCount nuevo y una impresora real
  siguen por validar en Windows. No se ha enviado ningún trabajo real.
- Siguen pendientes TReportBand/TBand/TReportField completos, diseñador,
  PDF directo, fuentes/colores por campo, edición in-place de subítems,
  ordenamiento de registros, enlace vivo y motores no Win64, WebView,
  mapas y 3D.
