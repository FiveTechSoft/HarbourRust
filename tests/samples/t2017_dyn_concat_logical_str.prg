// PERF6 (review 7 condition): a Dyn LOGICAL plus a Dyn STRING, both bare
// variables, so the borrowed pair carries tag 3 into the dispatch. Same
// registered BASE/1081 failure as before the borrow change.
PROCEDURE Main()
   LOCAL a, b
   a := .T.
   b := "x"
   ? a + b
   RETURN
