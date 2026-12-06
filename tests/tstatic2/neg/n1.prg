THREAD STATIC total := 0
PROCEDURE Main()
   hb_threadStart( @Worker() )
   ? Bump()
RETURN
FUNCTION Bump()
   total := total + 5
RETURN total
FUNCTION Worker()
RETURN NIL
