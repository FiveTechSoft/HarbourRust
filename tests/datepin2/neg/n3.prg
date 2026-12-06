PROCEDURE Main()
   ? GuardedDay( Date() )
   RETURN
FUNCTION GuardedDay( when )
   IF HB_ISNUMERIC( when ) = .T.
      when := Date()
   ENDIF
   RETURN when
