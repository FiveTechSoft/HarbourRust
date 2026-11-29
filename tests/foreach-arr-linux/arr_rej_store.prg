FUNCTION Main()
   LOCAL a := {}
   LOCAL x, h := { "k" => 1 }
   aadd( a, 1 )
   FOR EACH x IN a
      h["k"] := x:__enumbase()
   NEXT
RETURN NIL
