FUNCTION M()
   LOCAL a := { {1, 2, 3}, {4, 5, 6} }
RETURN a
FUNCTION Main()
   ? M()[2][3]
RETURN NIL
