FUNCTION Main()
   LOCAL a := {}
   LOCAL x
   aadd( a, 7 )
   aadd( a, 8 )
   BEGIN SEQUENCE
      FOR EACH x IN a
         ? Len( x:__enumbase() )
         BREAK
      NEXT
   END SEQUENCE
   ? "done"
RETURN NIL
