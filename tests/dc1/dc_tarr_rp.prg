PROCEDURE Main()
   LOCAL s := "Hello", w
   w := {1, 2}
   ? "R[" + Right(s, w) + "]"
   ? "P[" + PadL("ab", w) + "]"
RETURN
