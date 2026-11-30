PROCEDURE Main()
   LOCAL x := 3000000000
   LOCAL i
   FOR i := 1 TO 3
      x := x * 1000
      QOut( i )
   NEXT
   QOut( x )
RETURN
