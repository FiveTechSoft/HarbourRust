FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN Val( "2" )
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 0
   QOut( y )
RETURN
