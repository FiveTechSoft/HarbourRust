PROCEDURE Main()
   ? GuardDay( Date() )
   RETURN
FUNCTION GuardDay( stamp )
   LOCAL out := Date()
   Month( stamp )
   IF stamp == NIL
      stamp := 0
   ELSE
      out := stamp
   ENDIF
   RETURN out
