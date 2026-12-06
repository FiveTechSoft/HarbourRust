PROCEDURE Main()
   ? F( 0d20261206 )
   RETURN
FUNCTION F( d )
   IF HB_ISNUMERIC( d )
      d := Date()
   ENDIF
   IF HB_ISARRAY( d )
      d := Date()
   ENDIF
   RETURN d
