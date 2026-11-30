PROCEDURE Main()
   LOCAL s := "Hello", w
   w := 3
   ? "1[" + Right(s, w) + "]"
   w := -1
   ? "2[" + Right(s, w) + "]"
   w := 0
   ? "3[" + Right(s, w) + "]"
   w := 10
   ? "4[" + Right(s, w) + "]"
RETURN
