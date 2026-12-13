PROCEDURE Main()
   LOCAL i
   LOCAL s := "q"
   FOR i := 1 TO 100000
      s := s + "a"
   NEXT
   ? "done"
   RETURN
