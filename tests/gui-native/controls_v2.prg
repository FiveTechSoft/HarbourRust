// V0002: HarbourBuilder native UI API, Win64. Close with X.
FUNCTION ClickToolbar()
   MsgInfo("Toolbar OnClick desde PRG")
RETURN 0

FUNCTION ShowModalDemo()
   LOCAL d, result
   d := UI_FormNew("Dialogo modal", 360, 180)
   UI_LabelNew(d, "Cierra esta ventana para volver al formulario", 15, 20, 320, 50)
   result := UI_FormShowModal(d)
   ? "Modal result:", result
RETURN 0

FUNCTION ChooseFileDemo()
   LOCAL file
   file := HrGuiOpenFile("Seleccionar archivo")
   IF file != NIL
      ? "Archivo:", file
   ENDIF
RETURN 0

FUNCTION TickDemo()
   ? "Timer OnTimer"
RETURN 0

FUNCTION ChangeDemo()
   ? "OnChange"
RETURN 0

FUNCTION Main()
   LOCAL f, menu, pop, tool, idx, t, root, child, tab, dt, cal, rich, br, timer, b, p
   f := UI_FormNew("HarbourRust GUI V0002", 900, 700)
   IF f == NIL
      ? "Error:", HrGuiError()
      RETURN NIL
   ENDIF

   UI_MenuBarCreate(f)
   pop := UI_MenuPopupAdd(f, "&Archivo")
   UI_MenuItemAddEx(f, pop, "&Abrir archivo", { || ChooseFileDemo() })
   UI_MenuSepAdd(f, pop)
   UI_MenuItemAddEx(f, pop, "&Dialogo modal", { || ShowModalDemo() })

   tool := UI_ToolBarNew(f)
   idx := UI_ToolBtnAdd(tool, "Accion", "")
   UI_ToolBtnOnClick(tool, idx, { || ClickToolbar() })
   UI_ToolBtnAddSep(tool)
   idx := UI_ToolBtnAdd(tool, "Modal", "")
   UI_ToolBtnOnClick(tool, idx, { || ShowModalDemo() })

   UI_StatusBarCreate(f)
   HrGuiStatusParts(f, 330)
   UI_StatusBarSetText(f, 0, "HarbourRust + HarbourBuilder")
   UI_StatusBarSetText(f, 1, "V0002")

   t := UI_TreeViewNew(f, 15, 55, 215, 190)
   root := HrGuiTreeAdd(t, 0, "Inventario")
   child := HrGuiTreeAdd(t, root, "Productos")
   HrGuiTreeAdd(t, root, "Clientes")
   HrGuiTreeExpand(t, root)
   HrGuiTreeSelect(t, child)
   UI_OnEvent(t, "OnChange", { || ChangeDemo() })

   tab := UI_TabControlNew(f, 245, 55, 295, 190)
   HrGuiTabAdd(tab, "General")
   HrGuiTabAdd(tab, "Existencias")
   UI_TabControlSetSel(tab, 0)
   UI_OnEvent(tab, "OnChange", { || ChangeDemo() })

   dt := UI_DateTimePickerNew(f, 555, 55, 290, 26)
   HrGuiDateSet(dt, 2026, 12, 25)
   cal := UI_MonthCalendarNew(f, 555, 90, 290, 160)
   HrGuiDateSet(cal, 2026, 12, 25)
   ? "Fecha:", HrGuiDateGet(dt)

   b := UI_BitBtnNew(f, "Modal", 15, 260, 105, 30)
   UI_OnEvent(b, "OnClick", { || ShowModalDemo() })
   b := UI_SpeedBtnNew(f, "Abrir archivo", 125, 260, 120, 30)
   UI_OnEvent(b, "OnClick", { || ChooseFileDemo() })

   rich := UI_RichEditNew(f, 15, 305, 525, 100)
   UI_SetProp(rich, "cText", "Control RichEdit nativo de Windows")
   UI_ShapeNew(f, 555, 270, 80, 55)
   UI_BevelNew(f, 650, 270, 195, 55)

   p := HrGuiTrackBarNew(f, 555, 340, 290, 45)
   HrGuiTrackSet(p, 60)
   p := UI_ProgressBarNew(f, 555, 390, 290, 22)
   HrGuiProgressSet(p, 70)
   ? "Progress:", HrGuiProgressGet(p)

   // Static DBGrid surface: data provided explicitly, no RDD binding yet.
   br := UI_DBGridNew(f, 15, 425, 830, 160)
   UI_BrowseAddCol(br, "Clave", "", 120, 0)
   UI_BrowseAddCol(br, "Producto", "", 300, 0)
   UI_BrowseAddCol(br, "Precio", "", 140, 1)
   UI_BrowseSetCell(br, 0, 0, "001")
   UI_BrowseSetCell(br, 0, 1, "Cafe")
   UI_BrowseSetCell(br, 0, 2, "25.00")
   UI_BrowseSetCell(br, 1, 0, "002")
   UI_BrowseSetCell(br, 1, 1, "Leche")
   UI_BrowseSetCell(br, 1, 2, "32.00")
   ? "Filas:", HrGuiBrowseRowCount(br)
   ? "Celda:", UI_BrowseGetCell(br, 0, 1)

   timer := UI_TimerNew(f, 10000)
   UI_OnEvent(timer, "OnTimer", { || TickDemo() })
   ? "GUI error:", HrGuiError()
   UI_FormRun(f)
RETURN NIL
