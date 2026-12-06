PROCEDURE Main()
   ? EnsureDay( 0d20261206 )
   RETURN
FUNCTION EnsureDay( when )
   IF .NOT. HB_ISDATE( when )
      when := Date()
   ENDIF
   RETURN when
