PROCEDURE Main()
   LOCAL s := "a"
   LOCAL i := 0
   s := s + "x"
   ? s + "<", ( i := i + 1 ), s + ">", ( i := i + 1 )
   ? "i=", i
   RETURN
