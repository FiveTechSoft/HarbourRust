// DBF + native GUI diagnostics: validate every phase, including before DBF.
FUNCTION Main()
   LOCAL f, br, row := 0, cKey, cProduct, cPrice

   f := UI_FormNew("HarbourRust DBGrid + DBF", 680, 420)
   ? "Formulario:", f, "error:", HrGuiError()
   ? "Etapa formulario:", HrGuiFormStage(), "Win32:", HrGuiWinError()
   ? "Tags titulo, ancho, alto:", HrGuiFormArgTag(1), HrGuiFormArgTag(2), HrGuiFormArgTag(3)
   IF f == NIL
      RETURN NIL
   ENDIF

   br := UI_DBGridNew(f, 20, 25, 620, 315)
   ? "DBGrid:", br, "error:", HrGuiError()
   IF br == NIL
      UI_FormClose(f)
      RETURN NIL
   ENDIF

   UI_BrowseAddCol(br, "Clave", "", 100, 0)
   UI_BrowseAddCol(br, "Producto", "", 240, 0)
   UI_BrowseAddCol(br, "Precio", "", 140, 1)
   ? "Columnas:", UI_BrowseColCount(br), "error:", HrGuiError()
   ? "Filas antes de DBF:", HrGuiBrowseRowCount(br), "error:", HrGuiError()

   dbUseArea(.T., "DBFNTX", "tests/gui-native/products_v3.dbf", "PROD", .F., .T.)
   dbGoTop()
   ? "DBGrid despues de abrir DBF:", br, "error:", HrGuiError()
   DO WHILE !Eof()
      cKey := FieldGet(1)
      cProduct := FieldGet(2)
      cPrice := FieldGet(3)
      ? "DBF:", row, cKey, cProduct, cPrice
      UI_BrowseSetCell(br, row, 0, cKey)
      ? "  Error clave:", HrGuiError()
      UI_BrowseSetCell(br, row, 1, cProduct)
      ? "  Error producto:", HrGuiError()
      UI_BrowseSetCell(br, row, 2, cPrice)
      ? "  Error precio:", HrGuiError()
      row := row + 1
      dbSkip()
   ENDDO

   ? "Filas antes de cerrar DBF:", HrGuiBrowseRowCount(br), "error:", HrGuiError()
   dbCloseArea()
   ? "Registros DBF:", row
   ? "DBGrid final:", br
   ? "Filas GUI:", HrGuiBrowseRowCount(br)
   ? "GUI error:", HrGuiError()
   UI_FormRun(f)
RETURN NIL
