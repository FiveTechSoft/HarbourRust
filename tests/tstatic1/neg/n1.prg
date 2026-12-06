PROCEDURE Main()
   hb_threadStart( @Worker() )
   ? Count()
RETURN
FUNCTION Count()
   THREAD STATIC hits := 0
   hits := hits + 1
RETURN hits
FUNCTION Worker()
RETURN NIL
