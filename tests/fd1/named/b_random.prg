FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN hb_Random()
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 0
   QOut( y )
RETURN
