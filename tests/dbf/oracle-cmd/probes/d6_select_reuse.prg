FUNCTION Main()
   USE people NEW
   USE empty NEW ALIAS e2
   USE people2 NEW ALIAS p2
   ? Select(), Alias(), Alias(1), Alias(2), Alias(3)
   SELECT e2
   USE
   ? Select(), Alias(), Used(), Alias(2)
   USE people3 NEW ALIAS p3
   ? Select(), Alias(), Alias(2)
   SELECT 1
   USE
   USE people4 NEW ALIAS e4
   ? Select(), Alias()
   SELECT 1
   ? Select(), Alias(), Used()
   CLOSE DATABASES
   ? Select()
RETURN NIL
