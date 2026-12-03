function Main()
   local a := {1,2,3}
   local c := {7,8,9}
   local b := {0,0,0}
   a[1] := 5
   b := a
   c[2] := 1
   ? b[1], a[3], c[2]
return nil
