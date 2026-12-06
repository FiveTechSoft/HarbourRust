PROCEDURE Main()
   ? PickDay( 0d20261206 )
   RETURN
FUNCTION PickDay( stamp )
   IF stamp == NIL
      stamp := Date()
   ENDIF
   RETURN stamp
