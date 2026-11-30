FUNCTION Main()
   USE people
   ? Alias(), Select(), Used(), LastRec(), RecNo(), Eof(), Bof()
   GO BOTTOM
   ? RecNo(), name, qty
   SKIP
   ? RecNo(), Eof()
   USE
   ? Alias(), Used()
RETURN NIL
