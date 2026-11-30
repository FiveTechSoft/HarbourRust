FUNCTION Main()
   LOCAL n := 4
   USE people
   GO 3
   ? RecNo(), name
   GOTO 5
   ? RecNo(), name
   GO TOP
   ? RecNo(), Bof(), Eof()
   GOTO BOTTOM
   ? RecNo(), Bof(), Eof()
   GO n
   ? RecNo()
   GO n + 2
   ? RecNo()
   GOTO n * 2
   ? RecNo()
   GO LastRec()
   ? RecNo(), Eof()
   GO LastRec() + 1
   ? RecNo(), Eof()
   GO 0
   ? RecNo(), Eof(), Bof()
   GO -1
   ? RecNo(), Eof(), Bof()
   GO 99
   ? RecNo(), Eof(), Bof()
   GO TOP
   GO Top
   ? RecNo()
   USE
RETURN NIL
