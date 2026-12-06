PROCEDURE Main()
   ? PickDay( Date() )
   RETURN
FUNCTION PickDay( stamp )
   IF stamp == NIL
      stamp := Date()
   ENDIF
   RETURN stamp
