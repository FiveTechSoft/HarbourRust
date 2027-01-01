// Regression for root -> centered modal -> maximized modal -> root.
// Both the X and the Volver buttons must unwind exactly one window.
STATIC nRoot := 0
STATIC nManager := 0
STATIC nViewer := 0

FUNCTION Main()
   LOCAL b
   nRoot := Int(UI_FormNew("1 - Ventana principal",600,350))
   UI_LabelNew(nRoot,"Al cerrar las hijas debe volver a esta ventana.",20,20,540,24)
   b := UI_ButtonNew(nRoot,"Abrir administrador",20,65,220,35)
   UI_OnEvent(b,"OnClick",{|| OpenManager()})
   b := UI_ButtonNew(nRoot,"Salir",20,115,220,35)
   UI_OnEvent(b,"OnClick",{|| ExitRoot()})
   ACTIVATE WINDOW nRoot CENTERED MAXIMIZED AUTOLAYOUT
   nRoot := 0
   ? "FIN: control devuelto al programa"
RETURN NIL

FUNCTION OpenManager()
   LOCAL b, nResult := 0
   nManager := Int(UI_FormNew("2 - Administrador",500,300))
   UI_LabelNew(nManager,"Cierre el visor y vuelva aqui.",20,20,445,26)
   b := UI_ButtonNew(nManager,"Abrir visor",20,65,180,35)
   UI_OnEvent(b,"OnClick",{|| OpenViewer()})
   b := UI_ButtonNew(nManager,"Volver al menu",20,115,180,35)
   UI_OnEvent(b,"OnClick",{|| ExitManager()})
   ACTIVATE DIALOG nManager CENTERED RESULT nResult
   nManager := 0
RETURN 0

FUNCTION OpenViewer()
   LOCAL b, nResult := 0
   nViewer := Int(UI_FormNew("3 - Visor",800,500))
   UI_LabelNew(nViewer,"Pruebe Volver y la X de Windows.",20,20,740,26)
   b := UI_ButtonNew(nViewer,"Volver a conexiones",20,65,220,35)
   UI_OnEvent(b,"OnClick",{|| ExitViewer()})
   ACTIVATE DIALOG nViewer CENTERED MAXIMIZED AUTOLAYOUT RESULT nResult
   nViewer := 0
RETURN 0

FUNCTION ExitViewer()
   HrGuiEndModal(nViewer,0)
RETURN 0

FUNCTION ExitManager()
   HrGuiEndModal(nManager,0)
RETURN 0

FUNCTION ExitRoot()
   UI_FormClose(nRoot)
RETURN 0
