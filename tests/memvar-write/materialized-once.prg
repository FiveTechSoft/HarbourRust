PROC Main()
   LOCAL passes := 0
   LOCAL fragment := SubStr("ABC", 2)
   LOCAL formed := Build(@passes, fragment)
   M->holder := formed
   ? passes, M->holder == "B" + Chr(0) + "done"
RETURN
STATIC FUNCTION Build(passes, fragment)
   passes++
RETURN Left(fragment, 1) + Chr(0) + "done"
