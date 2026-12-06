PROCEDURE Main()
   ? SpanOf( Date() )
   RETURN
FUNCTION SpanOf( when )
   LOCAL base := Date()
   Year( when )
   when := when - base
   RETURN when
