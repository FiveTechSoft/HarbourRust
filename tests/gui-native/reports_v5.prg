// Win64 native DBF Browse and paginated printer report.
// Compile with --with=gui/dbbrowse.prg. No automatic printing or DBF writes.
STATIC nBrowse := 0
STATIC nEdit := 0

FUNCTION ReportGrid()
   ? "Impresion tabla:", HrGuiPrintBrowse(nBrowse, "Catalogo de productos", 2)
RETURN 0

FUNCTION ReportText()
   LOCAL c := "Reporte de ejemplo" + Chr(13) + Chr(10) + "Segunda linea" + Chr(10) + "Tercera linea"
   ? "Impresion texto:", HrGuiPrintReport("HarbourRust V0005", c, 2)
RETURN 0

FUNCTION ReportEdit()
   LOCAL row
   row := HrGuiBrowseGetSelected(nBrowse)
   IF row >= 0
      UI_BrowseSetCell(nBrowse, row, 1, UI_GetProp(nEdit, "cText"))
      ? "Celda editada:", UI_BrowseGetCell(nBrowse, row, 1)
   ELSE
      MsgInfo("Selecciona una fila")
   ENDIF
RETURN 0

FUNCTION Main()
   LOCAL f, b, h, n
   f := UI_FormNew("HarbourRust GUI V0005 - Reportes", 780, 480)
   IF f == NIL
      ? "Error GUI:", HrGuiError()
      RETURN NIL
   ENDIF
   h := UI_DBGridNew(f, 15, 15, 710, 260)
   nBrowse := Int(h)
   UI_BrowseAddCol(h, "Clave", "", 120, 0)
   UI_BrowseAddCol(h, "Producto", "", 300, 0)
   UI_BrowseAddCol(h, "Precio", "", 140, 1)
   ? "Estilo:", HrGuiBrowseStyle(h, .T., .T.)
   ? "Colores:", HrGuiBrowseColors(h, 0, 16777215)
   ? "Encabezado:", HrGuiBrowseSetHeader(h, 1, "Descripcion del producto")
   ? "Titulo columna:", HrGuiBrowseGetHeader(h, 1)
   dbUseArea(.T., "DBFNTX", "tests/gui-native/products_v3.dbf", "PROD", .F., .T.)
   n := HrDbBrowseLoad(h)
   ? "Filas cargadas:", n
   ? "Registros DBF:", RecCount()
   dbCloseArea()
   IF n > 0
      ? "Seleccion:", HrGuiBrowseSelect(h, 0)
      ? "Fila seleccionada:", HrGuiBrowseGetSelected(h)
   ENDIF
   UI_LabelNew(f, "Editar producto seleccionado (solo en tabla)", 15, 285, 500, 25)
   nEdit := Int(UI_EditNew(f, "Cafe mexicano", 15, 315, 300, 28))
   b := UI_ButtonNew(f, "Aplicar", 325, 315, 130, 28)
   UI_OnEvent(b, "OnClick", { || ReportEdit() })
   b := UI_ButtonNew(f, "Imprimir tabla...", 15, 365, 180, 32)
   UI_OnEvent(b, "OnClick", { || ReportGrid() })
   b := UI_ButtonNew(f, "Imprimir texto...", 205, 365, 180, 32)
   UI_OnEvent(b, "OnClick", { || ReportText() })
   ? "GUI error:", HrGuiError()
   UI_FormRun(f)
RETURN NIL
