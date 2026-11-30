FUNCTION GiveF()
RETURN 3.7
PROCEDURE Main()
   LOCAL s := "Hello", w
   w := GiveF()
   ? "L[" + Left(s, w) + "]"
RETURN
