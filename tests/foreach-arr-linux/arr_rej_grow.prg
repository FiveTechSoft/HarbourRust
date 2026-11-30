FUNCTION Main()
   LOCAL a := {}
   LOCAL x
   aadd( a, 7 )
   aadd( a, 8 )
   FOR EACH x IN a
      aadd( a, 1 )
      ? Len( x:__enumbase() )
      IF Len(a) > 6
         EXIT
      ENDIF
   NEXT
RETURN NIL
