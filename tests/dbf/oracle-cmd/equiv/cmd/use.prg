FUNCTION Main()
   USE people
   USE empty ALIAS ee READONLY
   USE "people.dbf" ALIAS "Z1" SHARED READONLY NEW
   USE people NEW ALIAS pa
   CLOSE pa
   CLOSE
   USE people INDEX ix NEW
   SET INDEX TO ix
   SET INDEX TO
   SET INDEX TO "ix"
   SET ORDER TO 1
   SEEK "a"
   SEEK "a" SOFTSEEK
   USE
RETURN NIL
