FUNCTION Main()
   USE people
   GO TOP
   SKIP -1
   ? RecNo(), Bof(), Eof(), name
   GO 12
   SKIP
   ? RecNo(), Bof(), Eof()
   SKIP -1
   ? RecNo(), Bof(), Eof(), name
   GO 99
   ? RecNo(), Eof()
RETURN NIL
