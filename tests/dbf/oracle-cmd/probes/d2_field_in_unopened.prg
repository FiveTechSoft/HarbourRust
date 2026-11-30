FUNCTION Main()
   FIELD qty IN people
   FIELD name IN empty
   USE people
   dbGoto(2)
   ? qty
   USE
RETURN NIL
