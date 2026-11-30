FUNCTION Main()
   LOCAL a := {}
   LOCAL x
   aadd( a, 7 )
   aadd( a, 8 )
   aadd( a, 9 )
   FOR EACH x IN a
      IF x:__enumindex() == 2
         EXIT
      ENDIF
      ? ValType( x:__enumbase() ), Len( x:__enumbase() )
   NEXT
   ? Len( a )
RETURN NIL
