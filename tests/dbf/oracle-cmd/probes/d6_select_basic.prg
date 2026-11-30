FUNCTION Main()
   ? Select(), Alias(), Used()
   USE people NEW
   ? Select(), Alias(), Used()
   USE empty NEW
   ? Select(), Alias(), Used(), LastRec()
   SELECT people
   ? Select(), Alias(), LastRec(), name
   SELECT 2
   ? Select(), Alias(), LastRec()
   SELECT 1
   ? Select(), Alias(), LastRec()
   SELECT 5
   ? Select(), Alias(), Used()
   SELECT 0
   ? Select(), Alias(), Used()
   ? Alias(1), Alias(2), Alias(3), "[" + Alias(9) + "]"
   ? Select("people"), Select("EMPTY"), Select("none")
   CLOSE DATABASES
   ? Select(), Alias(), Used()
RETURN NIL
