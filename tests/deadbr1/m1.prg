PROCEDURE Main()
   ? AcctDay( Date() )
   RETURN
FUNCTION AcctDay( when )
   LOCAL out := Date()
   IF HB_ISNUMERIC( when ) = .T.
      out := when
   ELSE
      out := Date()
   ENDIF
   RETURN out
