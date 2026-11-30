FUNCTION Main()
   LOCAL n := 2
   USE people
   SKIP
   ? RecNo()
   SKIP 3
   ? RecNo()
   SKIP -2
   ? RecNo()
   SKIP 0
   ? RecNo(), Bof(), Eof()
   SKIP n
   ? RecNo()
   SKIP -n
   ? RecNo()
   SKIP n + 1
   ? RecNo()
   SKIP 100
   ? RecNo(), Eof(), Bof()
   SKIP
   ? RecNo(), Eof(), Bof()
   SKIP -1
   ? RecNo(), Eof(), Bof()
   GO TOP
   SKIP -100
   ? RecNo(), Eof(), Bof()
   SKIP -1
   ? RecNo(), Eof(), Bof()
   SKIP 0
   ? RecNo(), Eof(), Bof()
   USE
RETURN NIL
