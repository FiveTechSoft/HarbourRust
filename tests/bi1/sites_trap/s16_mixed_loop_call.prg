FUNCTION F( n )
   LOCAL r := 1
   LOCAL i
   FOR i := 1 TO n
      r := r * 100000
   NEXT
RETURN r
PROCEDURE Main()
   QOut( F( 2 ) )
   QOut( F( 3 ) )
   QOut( F( 4 ) )
RETURN
