FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN 10 / 4
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 2
   QOut( y )
RETURN
