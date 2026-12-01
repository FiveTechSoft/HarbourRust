FUNCTION Main()
   LOCAL a := {{1, 2}, {3, 4}}
   AEval(a[1], {|x| QOut(x)})
RETURN NIL
