FUNCTION TakeIt( p )
   ? ValType( p ), Len( p )
RETURN 0
FUNCTION Main()
   LOCAL a := {}
   LOCAL x
   aadd( a, 7 )
   aadd( a, 8 )
   FOR EACH x IN a
      TakeIt( x:__enumbase() )
   NEXT
RETURN NIL
