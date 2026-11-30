FUNCTION Main()
   FIELD name, qty
   USE people
   dbGoto(2)
   ? name, qty
   ? FIELD->name, people->qty
   USE
RETURN NIL
