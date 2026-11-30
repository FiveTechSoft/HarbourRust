FUNCTION Main()
   USE people
   GO 2
   ? Deleted()
   DELETE
   ? Deleted(), RecNo()
   SKIP
   ? RecNo(), Deleted()
   SKIP -1
   ? RecNo(), Deleted()
   RECALL
   ? Deleted()
   GO 4
   ? Deleted()
   RECALL
   ? Deleted()
   RECALL
   ? Deleted()
   DELETE
   DELETE
   ? Deleted()
   USE
   USE people
   GO 4
   ? Deleted()
   GO 2
   ? Deleted()
   USE
RETURN NIL
