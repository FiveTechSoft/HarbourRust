THREAD STATIC total := 0
PROCEDURE Main()
   ? Bump()
   ? Bump()
   ? total
RETURN
FUNCTION Bump()
   total := total + 5
RETURN total
