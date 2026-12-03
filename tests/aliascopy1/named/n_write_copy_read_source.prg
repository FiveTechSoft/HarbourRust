function Main()
   local a := {1,2,3}
   local b := a
   ? Len(b), b[1]
   b[1] := b[1] + 1
   ? a[1]
return nil
