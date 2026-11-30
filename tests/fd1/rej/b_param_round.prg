FUNCTION Gf( f, round )
   IF f
      RETURN NIL
   ENDIF
RETURN Round( 10, 2 ) * round
PROCEDURE Main()
   LOCAL y := Gf( .F., 1 ) * 2
   QOut( y )
RETURN
