FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN Round( 10, 2 )
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 0
   QOut( y )
RETURN
