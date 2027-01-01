// Compile-only regression: a callback forwarded through a parameter.
FUNCTION Main()
   LOCAL f, b
   f := UI_FormNew("Event forwarding", 320, 180)
   b := UI_ButtonNew(f, "Test", 20, 20, 100, 30)
   RegisterClick(b, {|| Clicked()})
   UI_FormDestroy(f)
RETURN NIL

FUNCTION RegisterClick(nControl, bAction)
   UI_OnEvent(nControl, "OnClick", bAction)
RETURN 0

FUNCTION Clicked()
RETURN 1
