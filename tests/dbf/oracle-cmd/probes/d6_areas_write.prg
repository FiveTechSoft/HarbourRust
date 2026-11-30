FUNCTION Main()
   USE people NEW ALIAS pa
   USE people2 NEW ALIAS pb
   SELECT pa
   GO 3
   REPLACE qty WITH 111
   SELECT pb
   GO 5
   REPLACE qty WITH 222, name WITH "second"
   APPEND BLANK
   REPLACE name WITH "added"
   SELECT pa
   ? RecNo(), qty, LastRec()
   SELECT pb
   ? RecNo(), name, LastRec()
   GO 5
   ? qty, name
   SELECT pa
   GO 5
   ? qty, name
   DELETE
   SELECT pb
   ? Deleted()
   SELECT pa
   ? Deleted()
   CLOSE DATABASES
   USE people NEW
   USE people2 NEW
   GO 3
   ? Alias(), RecNo(), qty, Deleted()
   SELECT people
   GO 3
   ? Alias(), RecNo(), qty, Deleted()
   GO 5
   ? qty, Deleted()
   SELECT people2
   GO 5
   ? qty, name, Deleted()
   GO BOTTOM
   ? RecNo(), name
   CLOSE DATABASES
RETURN NIL
