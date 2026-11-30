FUNCTION Gf( f )
   LOCAL log := 1
   IF f
      RETURN NIL
   ENDIF
   log := log + 1
RETURN Log( 2 ) * log
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 2
   QOut( y )
RETURN
