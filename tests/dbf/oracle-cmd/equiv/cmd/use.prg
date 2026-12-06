FUNCTION Main()
   USE people
   USE empty ALIAS ee READONLY
   USE "people.dbf" ALIAS "Z1" SHARED READONLY NEW
   USE people NEW ALIAS pa
   CLOSE pa
   CLOSE
   USE
RETURN NIL
