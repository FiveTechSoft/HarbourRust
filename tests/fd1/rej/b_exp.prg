FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN Exp( 1 )
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 0
   QOut( y )
RETURN
