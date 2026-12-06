PROCEDURE Main()
   ? DiffOf( 0d20261206 )
   RETURN
FUNCTION DiffOf( when )
   LOCAL out := 0d20261201
   Year( when )
   IF when == NIL
      out := Date()
   ELSE
      when := when - out
   ENDIF
   RETURN when
