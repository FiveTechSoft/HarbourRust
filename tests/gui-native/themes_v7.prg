FUNCTION ThemeKMANAGER()
   GuiSetTheme("KMANAGER")
RETURN 0

FUNCTION ThemeDARK()
   GuiSetTheme("DARK")
RETURN 0

FUNCTION ThemeCLASSIC()
   GuiSetTheme("CLASSIC")
RETURN 0

FUNCTION ThemeMODERN()
   GuiSetTheme("MODERN")
RETURN 0

FUNCTION Main()
   LOCAL f, b, e, btn
   ? "Tema KMANAGER:", GuiSetTheme("KMANAGER")
   f := UI_FormNew("V7 - Temas KMANAGER", 680, 430)
   UI_LabelNew(f, "Catalogo de productos", 12, 12, 400, 24)
   e := UI_EditNew(f, "Buscar producto", 12, 40, 630, 26)
   b := UI_BrowseNew(f, 12, 76, 630, 260)
   UI_BrowseAddCol(b, "Codigo", "", 100, 0)
   UI_BrowseAddCol(b, "Producto", "", 330, 0)
   UI_BrowseAddCol(b, "Precio", "", 150, 1)
   UI_BrowseSetCell(b, 0, 0, "001")
   UI_BrowseSetCell(b, 0, 1, "Cafe")
   UI_BrowseSetCell(b, 0, 2, "25.00")
   UI_BrowseSetCell(b, 1, 0, "002")
   UI_BrowseSetCell(b, 1, 1, "Leche")
   UI_BrowseSetCell(b, 1, 2, "32.00")
   UI_BrowseSetCell(b, 2, 0, "003")
   UI_BrowseSetCell(b, 2, 1, "Pan")
   UI_BrowseSetCell(b, 2, 2, "18.00")
   ? "Columnas:", UI_BrowseColCount(b)
   ? "Filas:", HrGuiBrowseRowCount(b)
   ? "Celda:", UI_BrowseGetCell(b, 0, 1)
   ? "GUI error:", HrGuiError()
   HrGuiBrowseSelect(b, 0)
   btn := UI_ButtonNew(f, "KMANAGER", 12, 350, 145, 32)
   UI_OnEvent(btn, "OnClick", { || ThemeKMANAGER() })
   btn := UI_ButtonNew(f, "DARK", 172, 350, 145, 32)
   UI_OnEvent(btn, "OnClick", { || ThemeDARK() })
   btn := UI_ButtonNew(f, "CLASSIC", 332, 350, 145, 32)
   UI_OnEvent(btn, "OnClick", { || ThemeCLASSIC() })
   btn := UI_ButtonNew(f, "MODERN", 492, 350, 145, 32)
   UI_OnEvent(btn, "OnClick", { || ThemeMODERN() })
   UI_FormRun(f)
RETURN NIL
