FUNCTION Main()
   USE people SHARED READONLY NEW ALIAS xx
   ? LastRec(), xx->name
   USE
   USE empty NEW EXCLUSIVE ALIAS yy
   ? LastRec(), Eof()
   USE
RETURN NIL
