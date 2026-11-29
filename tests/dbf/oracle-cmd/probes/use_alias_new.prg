FUNCTION Main()
   USE people ALIAS pp NEW
   ? Alias(), Select()
   USE empty ALIAS ee NEW
   ? Alias(), Select(), Eof(), RecNo(), LastRec()
   CLOSE DATABASES
   ? Select(), Alias()
RETURN NIL
