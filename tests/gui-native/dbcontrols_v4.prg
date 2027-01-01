// Editable fixture, exclusive access. Save changes explicitly.
// Compile with --with=gui/dbcontrols.prg
FUNCTION Main()
   LOCAL f, p, hKey, hName, hCat, hActive
   f := UI_FormNew("HarbourRust DBControls V0004", 750, 330)
   IF f == NIL
      ? "GUI error:", HrGuiError()
      RETURN NIL
   ENDIF
   p := UI_PanelNew(f, 15, 15, 690, 250)
   UI_LabelNew(p, "Clave:", 10, 10, 100, 25)
   hKey := UI_DBTextNew(p, "", 120, 10, 250, 25)
   UI_LabelNew(p, "Producto:", 10, 45, 100, 25)
   hName := UI_DBEditNew(p, "", 120, 45, 300, 28)
   UI_LabelNew(p, "Categoria:", 10, 82, 100, 25)
   hCat := UI_DBComboBoxNew(p, 120, 82, 250, 120)
   UI_ComboAddItem(hCat, "Alimentos")
   UI_ComboAddItem(hCat, "Bebidas")
   hActive := UI_DBCheckBoxNew(p, "Activo", 120, 122, 180, 28)
   ? "Bind clave:", HrGuiDbBind(hKey, 1, 1)
   ? "Bind nombre:", HrGuiDbBind(hName, 2, 2)
   ? "Bind categoria:", HrGuiDbBind(hCat, 3, 3)
   ? "Bind activo:", HrGuiDbBind(hActive, 4, 4)
   HrDbNavigatorNew(p, 10, 180)
   IF !dbUseArea(.T., "DBFNTX", "tests/gui-native/products_edit_v4.dbf", "EDITTEST", .F., .F.)
      ? "No se pudo abrir el DBF de prueba"
      UI_FormClose(f)
      RETURN NIL
   ENDIF
   dbGoTop()
   ? "Registros:", LastRec()
   ? "Controles actualizados:", HrDbRefresh(f)
   ? "Producto:", UI_GetProp(hName, "cText")
   ? "Activo:", UI_GetProp(hActive, "lChecked")
   ? "GUI error:", HrGuiError()
   UI_FormRun(f)
   dbCloseArea()
RETURN NIL
