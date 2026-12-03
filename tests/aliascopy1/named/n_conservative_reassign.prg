function Main()
   local a := {1,2,3}
   local b := a
   b := {4,5,6}
   b[1] := 7
   ? a[1], b[1]
return nil
