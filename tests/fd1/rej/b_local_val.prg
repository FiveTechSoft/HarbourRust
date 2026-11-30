FUNCTION Gf( f )
   LOCAL val := 1
   IF f
      RETURN NIL
   ENDIF
   val := val + 1
RETURN Val( "2" + Chr( 46 ) + "5" ) * val
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 2
   QOut( y )
RETURN
