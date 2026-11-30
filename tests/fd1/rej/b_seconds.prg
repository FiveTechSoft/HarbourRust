FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN Seconds()
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 0
   QOut( y )
RETURN
