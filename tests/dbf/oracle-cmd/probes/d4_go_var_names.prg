FUNCTION Main()
   LOCAL go := 3, skip := 2
   USE people
   GOTO go
   ? RecNo()
   SKIP skip
   ? RecNo()
   go := 6
   ? go, skip
   GO go
   ? RecNo()
   USE
RETURN NIL
