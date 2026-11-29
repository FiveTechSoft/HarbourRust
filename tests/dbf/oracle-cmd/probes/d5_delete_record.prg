FUNCTION Main()
   LOCAL n := 5
   USE people
   DELETE RECORD 2
   ? RecNo(), Deleted()
   GO 1
   RECALL RECORD 2
   ? RecNo(), Deleted()
   DELETE RECORD n
   ? RecNo(), Deleted()
   DELETE RECORD n + 1
   ? RecNo(), Deleted()
   RECALL RECORD 4
   ? RecNo(), Deleted()
   USE
RETURN NIL
