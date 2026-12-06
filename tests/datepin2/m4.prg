PROCEDURE Main()
   ? EnsureDay( Date() )
   RETURN
FUNCTION EnsureDay( when )
   IF .NOT. HB_ISDATE( when )
      when := Date()
   ENDIF
   RETURN when
