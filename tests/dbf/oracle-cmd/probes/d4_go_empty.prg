FUNCTION Main()
   USE empty
   ? RecNo(), LastRec(), Eof(), Bof()
   GO TOP
   ? RecNo(), Eof(), Bof()
   GO BOTTOM
   ? RecNo(), Eof(), Bof()
   GO 1
   ? RecNo(), Eof(), Bof()
   SKIP
   ? RecNo(), Eof(), Bof()
   SKIP -1
   ? RecNo(), Eof(), Bof()
   USE
RETURN NIL
