FUNCTION Main()
   USE people
   DELETE RECORD 2
   ? RecNo()
   GO 2
   ? Deleted()
   RECALL RECORD 2
   GO 2
   ? Deleted()
   GO 1
   DELETE NEXT 3
   ? RecNo()
   GO 3
   ? Deleted()
   GO 4
   ? Deleted()
   DELETE ALL
   GO 6
   ? Deleted(), RecNo()
   RECALL ALL
   GO 6
   ? Deleted()
   USE
RETURN NIL
