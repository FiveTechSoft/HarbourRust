PROCEDURE Main()
   LOCAL s := "Hello", w
   w := 3
   ? "1[" + Left(s, w) + "]"
   w := -1
   ? "2[" + Left(s, w) + "]"
   w := 0
   ? "3[" + Left(s, w) + "]"
   w := 10
   ? "4[" + Left(s, w) + "]"
RETURN
