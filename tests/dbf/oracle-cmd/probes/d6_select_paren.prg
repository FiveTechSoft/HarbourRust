FUNCTION Main()
   LOCAL x := 2
   USE people NEW
   USE people2 NEW
   select(1)
   ? Select(), Alias()
   select (2)
   ? Select(), Alias()
   select( 1 )
   ? Select()
   select(x)
   ? Select()
   select (x - 1)
   ? Select()
   CLOSE DATABASES
RETURN NIL
