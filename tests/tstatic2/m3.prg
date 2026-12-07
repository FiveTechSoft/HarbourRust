THREAD STATIC seed := 1
PROCEDURE Main()
   ? UseIt()
RETURN
FUNCTION UseIt()
   seed := seed + 1
RETURN seed
