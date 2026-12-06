PROCEDURE Main()
   ? Normalize( Date(), .T. )
   RETURN
FUNCTION Normalize( when, mode )
   LOCAL out := Date()
   Year( when )
   IF mode
      when := 9
   ELSE
      out := when
   ENDIF
   when := Date()
   out := when
   RETURN out
