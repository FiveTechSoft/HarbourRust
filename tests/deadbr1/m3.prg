PROCEDURE Main()
   ? GuardDay( 0d20261206 )
   RETURN
FUNCTION GuardDay( stamp )
   LOCAL out := 0d20261201
   Month( stamp )
   IF stamp == NIL
      stamp := 0
   ELSE
      out := stamp
   ENDIF
   RETURN out
