FUNCTION Main()
   USE people NEW ALIAS pa
   USE empty NEW ALIAS pe
   CLOSE pa
   ? Select(), Used(), Alias(), Select("pa"), Select("pe")
   CLOSE PE
   ? Select(), Used(), Select("pa"), Select("pe")
   USE people NEW ALIAS pa
   USE empty NEW ALIAS pe
   SELECT pa
   CLOSE pe
   ? Select(), Alias(), Used()
RETURN NIL
