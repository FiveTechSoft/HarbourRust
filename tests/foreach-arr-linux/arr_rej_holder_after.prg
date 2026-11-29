FUNCTION Main()
   LOCAL a := {}
   LOCAL x, b, c
   aadd( a, 7 )
   aadd( a, 8 )
   FOR EACH x IN a
      b := x:__enumbase()
      c := x:__enumbase()
   NEXT
   ? ValType( b ), Len( b ), b[2], c[1]
RETURN NIL
