// Regression candidate: verify COM and GUI can coexist in single PE.
FUNCTION Main()
   LOCAL o, f
   o := CreateObject("Scripting.Dictionary")
   IF o != NIL
      ComCall(o, "Add", "prueba", "OK")
      ? ComGet(o, "Count")
      ComRelease(o)
   ELSE
      ? ComError()
   ENDIF
   f := UI_FormNew("COM + GUI", 360, 180)
   UI_LabelNew(f, "CreateObject + UI_FormNew", 16, 20, 280, 24)
   UI_FormRun(f)
RETURN NIL
