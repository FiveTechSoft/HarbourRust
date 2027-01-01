// Existing non-object array behavior must not be accidentally reclassified.
FUNCTION Main()
   LOCAL a := {}
   LOCAL b := {}
   AAdd(a, 7)
   AAdd(a, 13)
   AAdd(b, "first")
   AAdd(b, "second")
   ? Len(a), a[1], a[2]
   ? Len(b), b[1], b[2]
RETURN NIL
