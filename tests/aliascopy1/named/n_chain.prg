function Main()
   local a := {1,2,3}
   local b := a
   local c := b
   a[3] := 4
   ? c[3]
return nil
