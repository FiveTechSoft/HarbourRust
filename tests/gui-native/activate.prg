// Native GUI ACTIVATE smoke test (Windows x64).
STATIC nDialog := 0

FUNCTION AcceptDialog()
   HrGuiEndModal(nDialog,1)
RETURN 0

FUNCTION Main()
   LOCAL f, b, nResult
   nResult := 0
   nDialog := Int(UI_FormNew("ACTIVATE DIALOG",420,200))
   UI_LabelNew(nDialog,"Dialogo centrado",25,24,350,30)
   b := UI_ButtonNew(nDialog,"Aceptar",135,90,150,36)
   UI_OnEvent(b,"OnClick",{|| AcceptDialog()})
   ACTIVATE DIALOG nDialog CENTERED RESULT nResult
   nDialog := 0
   IF nResult != 1
      RETURN 0
   ENDIF

   f := Int(UI_FormNew("ACTIVATE WINDOW",900,500))
   UI_LabelNew(f,"Ventana maximizada con auto-layout",24,24,800,30)
   ACTIVATE WINDOW f CENTERED MAXIMIZED AUTOLAYOUT
RETURN NIL
