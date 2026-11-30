FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN Mod( 7, 3 )
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 0
   QOut( y )
RETURN
