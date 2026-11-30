FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN Sqrt( 5 )
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 0
   QOut( y )
RETURN
