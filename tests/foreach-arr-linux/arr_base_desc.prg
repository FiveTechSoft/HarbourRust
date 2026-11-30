FUNCTION Main()
   LOCAL a := {}
   LOCAL x
   aadd( a, 7 )
   aadd( a, 8 )
   aadd( a, 9 )
   FOR EACH x IN a DESCEND
      ? x:__enumindex(), ValType( x:__enumbase() ), Len( x:__enumbase() )
   NEXT
RETURN NIL
