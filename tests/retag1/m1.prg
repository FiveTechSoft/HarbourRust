PROCEDURE Main()
   ? SpanOf( 0d20261206 )
   RETURN
FUNCTION SpanOf( when )
   LOCAL base := 0d20261201
   Year( when )
   when := when - base
   RETURN when
