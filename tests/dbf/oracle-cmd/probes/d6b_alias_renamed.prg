FUNCTION Main()
   USE people NEW ALIAS y
   ? y->name, Alias()
   ? y->(RecNo())
   USE people2 NEW ALIAS z
   ? y->name, z->name
   CLOSE DATABASES
RETURN NIL
