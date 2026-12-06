PROCEDURE Main()
   ? DiffOf( Date() )
   RETURN
FUNCTION DiffOf( when )
   LOCAL out := Date()
   Year( when )
   IF when == NIL
      out := Date()
   ELSE
      when := when - out
   ENDIF
   RETURN when
