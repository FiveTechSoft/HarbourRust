PROCEDURE Main()
   ? Count()
   ? Count()
   ? Count()
RETURN
FUNCTION Count()
   THREAD STATIC hits := 0
   hits := hits + 1
RETURN hits
