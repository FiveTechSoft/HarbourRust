FUNCTION Main()
   LOCAL a := {}
   LOCAL x, b, n := 0
   aadd( a, 7 )
   aadd( a, 8 )
   FOR EACH x IN a
      DO WHILE n < 1
         b := x:__enumbase()
         n++
      ENDDO
   NEXT
   ? n
RETURN NIL
