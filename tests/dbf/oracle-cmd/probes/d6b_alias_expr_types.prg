FUNCTION Main()
   LOCAL n
   USE people NEW
   USE people2 NEW ALIAS other
   ? people->(Alias()), other->(Alias()), Select()
   ? people->(Deleted()), other->(Eof()), people->(name)
   n := people->(LastRec()) + other->(LastRec())
   ? n, Select()
   ? people->(other->(RecNo())), Select()
   other->(DbGoTo(4))
   people->(DbGoTo(2))
   ? other->name, people->name, Select(), RecNo()
   ? other->(Select()), people->(Select())
   CLOSE DATABASES
RETURN NIL
