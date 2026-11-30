PROCEDURE Main()
   LOCAL s := "Hello", w
   w := {|| 1}
   ? "L[" + Left(s, w) + "]"
RETURN
