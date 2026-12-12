PROC Main()
   LOCAL passes := 0
   LOCAL fragment := SubStr("ABC", 2)
   PRIVATE holder := "initial"
   M->holder := Build(@passes, fragment)
   ? passes, M->holder == "B" + Chr(0) + "done"
RETURN
STATIC FUNCTION Build(passes, fragment)
   passes++
RETURN Left(fragment, 1) + Chr(0) + "done"
