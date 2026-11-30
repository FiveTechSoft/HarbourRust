PROCEDURE Main()
   LOCAL s := "Hello", w
   w := 2.0 ^ 2000
   ? "L[" + Left(s, w) + "]"
   ? "R[" + Right(s, w) + "]"
   ? "P[" + PadL("ab", w) + "]"
RETURN
