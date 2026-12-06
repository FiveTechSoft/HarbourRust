PROCEDURE Main()
   ? AcctDay( 0d20261206 )
   RETURN
FUNCTION AcctDay( when )
   LOCAL out := 0d20261201
   IF HB_ISNUMERIC( when ) = .T.
      out := when
   ELSE
      out := when
   ENDIF
   RETURN out
