FUNCTION Main()
   LOCAL a := {}
   LOCAL x, b, n := 0
   aadd( a, 7 )
   aadd( a, 8 )
   FOR EACH x IN a
      DO CASE
      CASE n == 0
         b := x:__enumbase()
      OTHERWISE
         n := 1
      ENDCASE
   NEXT
   ? n
RETURN NIL
