PROCEDURE Main()
   LOCAL s := "Hello", a := {3, -1}
   ? "1[" + Left(s, a[1]) + "]"
   ? "2[" + Right(s, a[1]) + "]"
   ? "3[" + PadL("ab", a[1]) + "]"
   ? "4[" + Left(s, a[2]) + "]"
RETURN
