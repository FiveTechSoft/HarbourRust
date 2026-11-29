FUNCTION Main()
   USE people
   ? LastRec(), name
   USE empty ALIAS ee
   ? LastRec(), Eof(), ee->name
   USE people ALIAS Zed EXCLUSIVE
   ? LastRec(), zed->name
   USE people READONLY
   dbGoto(2)
   ? qty
   USE people ALIAS "q1" READONLY EXCLUSIVE
   dbGoto(3)
   ? q1->name, qty
   USE
RETURN NIL
