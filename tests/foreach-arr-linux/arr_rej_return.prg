FUNCTION F()
   LOCAL a := {}
   LOCAL x
   aadd( a, 1 )
   FOR EACH x IN a
      RETURN x:__enumbase()
   NEXT
RETURN NIL
FUNCTION Main()
   ? ValType( F() )
RETURN NIL
