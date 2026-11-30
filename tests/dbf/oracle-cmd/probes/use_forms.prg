FUNCTION Main()
   USE people.dbf
   ? Alias(), Select(), LastRec()
   USE people EXCLUSIVE
   ? Alias(), Select(), LastRec()
   USE people ALIAS Zed
   ? Alias(), Select(), Used()
   USE people READONLY
   ? Alias(), Select(), LastRec()
   USE people ALIAS "q1" EXCLUSIVE READONLY
   ? Alias(), Select()
   USE empty
   ? Alias(), Select(), LastRec(), Eof()
   USE
   ? Alias(), Select(), Used()
   USE
   ? Select()
RETURN NIL
