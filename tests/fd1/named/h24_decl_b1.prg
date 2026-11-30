PROCEDURE Main()
   LOCAL d := 1, x := { 1, 2, 3 }
   IF d == 1
      d := 0.5
   ELSE
      d := 2
   ENDIF
   ? x[ d + 1 ]
RETURN
