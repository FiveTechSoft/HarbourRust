FUNCTION Main()
   USE people NEW
   USE people2 NEW
   SELECT people
   GO 3
   SELECT people2
   GO 2
   ? people->name, people->qty, people2->name, Select()
   ? name, RecNo()
   ? PEOPLE->name, People2->qty, Select()
   SELECT people
   ? people2->name, name, Select()
   CLOSE DATABASES
RETURN NIL
