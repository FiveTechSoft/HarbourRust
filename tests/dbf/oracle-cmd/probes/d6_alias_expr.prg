FUNCTION Main()
   USE people NEW
   USE empty NEW
   SELECT people
   GO 3
   ? Select(), RecNo()
   ? empty->(LastRec()), Select()
   ? people->(RecNo()), Select()
   SELECT empty
   ? people->name, people->qty, Select()
   ? people->(RecNo()), people->(name), Select()
   ? people->(Eof()), empty->(Eof()), Select()
   people->(DbGoTo(7))
   ? people->(RecNo()), Select(), RecNo()
   REPLACE people->qty WITH 99
   ? people->qty
   SELECT people
   ? qty, RecNo()
   USE
   ? Select(), Alias()
RETURN NIL
