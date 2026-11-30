PROCEDURE Main()
   LOCAL s := "Hello", w
   w := Val("3.7")
   ? "L[" + Left(s, w) + "]"
   ? "R[" + Right(s, w) + "]"
   ? "P[" + PadL("ab", w) + "]"
RETURN
