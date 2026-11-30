PROCEDURE Main()
   LOCAL s := "Hello", w
   w := 2.0 ^ 60
   ? "L[" + Left(s, w) + "]"
   ? "R[" + Right(s, w) + "]"
RETURN
