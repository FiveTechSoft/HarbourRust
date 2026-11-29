FUNCTION Main()
   USE people2 NEW ALIAS a1
   USE people3 NEW ALIAS a2
   USE people4 NEW ALIAS a3
   USE people5 NEW ALIAS a4
   USE people6 NEW ALIAS a5
   USE people7 NEW ALIAS a6
   ? Select(), Alias()
   ? Alias(1), Alias(6), "[" + Alias(7) + "]"
   SELECT 6
   ? Alias(), RecNo()
   SELECT a3
   ? Select(), Alias()
   SELECT 0
   ? Select(), Used()
   USE people NEW
   ? Select(), Alias(), Used()
   SELECT 8
   ? Select(), Used()
RETURN NIL
