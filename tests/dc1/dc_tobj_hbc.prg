CREATE CLASS TOne
ENDCLASS
PROCEDURE Main()
   LOCAL s := "Hello", w
   w := TOne()
   ? "R[" + Right(s, w) + "]"
RETURN
