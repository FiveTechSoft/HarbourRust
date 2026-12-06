PROCEDURE Main()
   ? Normalize( 0d20261206, 0d20260630, .T. )
   RETURN
FUNCTION Normalize( when, seed, mode )
   LOCAL out := 0d20261201
   Year( when )
   IF mode
      when := 9
   ELSE
      out := when
   ENDIF
   when := seed
   out := when
   RETURN out
