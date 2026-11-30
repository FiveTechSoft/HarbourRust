FUNCTION Main()
   USE people
   ? LastRec()
   APPEND BLANK
   ? RecNo(), LastRec(), Eof(), Bof(), Deleted()
   ? "[" + name + "]", qty, price, ok, Empty(when)
   REPLACE name WITH "zulu"
   REPLACE qty WITH 42
   ? name, qty
   APPEND BLANK
   ? RecNo(), LastRec(), name
   GO TOP
   ? RecNo(), name
   USE
   USE people
   ? LastRec()
   GO BOTTOM
   ? RecNo(), "[" + name + "]", qty
   GO LastRec() - 1
   ? RecNo(), name, qty
   USE
RETURN NIL
