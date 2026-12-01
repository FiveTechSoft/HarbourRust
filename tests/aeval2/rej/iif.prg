FUNCTION Main()
   LOCAL l := .T.
   AEval(iif(l, {1, 2}, {3}), {|x| QOut(x)})
RETURN NIL
