FUNCTION S()
   LOCAL a := {}
   AAdd(a, "x")
RETURN a
FUNCTION Main()
   ? S()[1]
RETURN NIL
