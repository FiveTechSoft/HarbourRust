FUNCTION Main()
   USE empty
   ? LastRec(), Eof(), RecNo()
   APPEND BLANK
   ? LastRec(), Eof(), RecNo(), Bof()
   REPLACE name WITH "one"
   ? name
   USE
RETURN NIL
