// V4 desktop controls. Printing is performed only on explicit button click.
STATIC nEditor := 0
STATIC nNeedle := 0
STATIC nReplacement := 0
STATIC nPopup := 0

FUNCTION FindDemo()
   ? "Posicion:", HrGuiFindText(nEditor, UI_GetProp(nNeedle, "cText"), 0)
RETURN 0

FUNCTION ReplaceDemo()
   ? "Reemplazo:", HrGuiReplaceText(nEditor, UI_GetProp(nNeedle, "cText"), UI_GetProp(nReplacement, "cText"), 0)
RETURN 0

FUNCTION FontDemo()
   LOCAL face
   face := HrGuiChooseFont("Segoe UI", 10)
   IF ValType(face) == "C" .AND. Len(face) > 0
      ? "Fuente:", face, HrGuiFontPoint10(), HrGuiFontStyle()
      ? "Aplicada:", HrGuiApplyFont(nEditor)
   ENDIF
RETURN 0

FUNCTION PrintDemo()
   ? "Impresion:", HrGuiPrintText("HarbourRust", UI_GetProp(nEditor, "cText"))
RETURN 0

FUNCTION PopupDemo()
   MsgInfo("Menu emergente desde PRG")
RETURN 0

FUNCTION OpenPopupDemo()
   UI_PopupMenuShow(nPopup)
RETURN 0

FUNCTION Main()
   LOCAL f, p, b
   f := UI_FormNew("HarbourRust GUI V0004", 750, 340)
   IF f == NIL
      ? "GUI error:", HrGuiError()
      RETURN NIL
   ENDIF
   p := UI_PanelNew(f, 15, 15, 690, 260)
   UI_LabelNew(p, "Editor", 10, 10, 110, 25)
   nEditor := Int(UI_EditNew(p, "Cafe y Leche", 10, 38, 650, 28))
   UI_LabelNew(p, "Buscar", 10, 83, 100, 25)
   nNeedle := Int(UI_EditNew(p, "Cafe", 120, 80, 220, 28))
   b := UI_ButtonNew(p, "Buscar", 355, 80, 120, 28)
   UI_OnEvent(b, "OnClick", { || FindDemo() })
   UI_LabelNew(p, "Reemplazar", 10, 120, 100, 25)
   nReplacement := Int(UI_EditNew(p, "Te", 120, 117, 220, 28))
   b := UI_ButtonNew(p, "Reemplazar", 355, 117, 120, 28)
   UI_OnEvent(b, "OnClick", { || ReplaceDemo() })
   b := UI_ButtonNew(p, "Fuente...", 10, 170, 140, 32)
   UI_OnEvent(b, "OnClick", { || FontDemo() })
   b := UI_ButtonNew(p, "Imprimir...", 160, 170, 140, 32)
   UI_OnEvent(b, "OnClick", { || PrintDemo() })
   b := UI_ButtonNew(p, "Menu emergente", 310, 170, 160, 32)
   UI_OnEvent(b, "OnClick", { || OpenPopupDemo() })
   nPopup := Int(UI_PopupMenuNew(f))
   UI_MenuItemAddEx(f, nPopup, "Accion de prueba", { || PopupDemo() })
   ? "Buscar Cafe:", HrGuiFindText(nEditor, "Cafe", 0)
   ? "Reemplazar Cafe:", HrGuiReplaceText(nEditor, "Cafe", "Te", 0)
   ? "Texto:", UI_GetProp(nEditor, "cText")
   UI_SetProp(nEditor, "cText", "Cafe y Leche")
   ? "GUI error:", HrGuiError()
   UI_FormRun(f)
RETURN NIL
