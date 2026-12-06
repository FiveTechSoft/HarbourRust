PROCEDURE Main()
   ? GuardedDay( 0d20261206 )
   RETURN
FUNCTION GuardedDay( when )
   IF HB_ISNUMERIC( when ) = .T.
      when := Date()
   ENDIF
   RETURN when
