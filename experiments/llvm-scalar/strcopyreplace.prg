PROCEDURE Main()
   LOCAL s := "ab"
   LOCAL t := "q"
   s := s + "c"
   t := s
   s := s + "X"
   ? t
   ? s
   RETURN
