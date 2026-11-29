FUNCTION Main()
   LOCAL a := {}
   LOCAL x, b
   aadd( a, 7 )
   aadd( a, 8 )
   aadd( a, 9 )
   FOR EACH x IN a
      b := x:__enumbase()
      b[1] := 99
   NEXT
   ? a[1], a[2], a[3]
RETURN NIL
