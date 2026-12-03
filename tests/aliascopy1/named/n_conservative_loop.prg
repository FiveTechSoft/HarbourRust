function Main()
   local a := {1,2,3}
   local b := {0,0,0}
   local i
   for i := 1 to 2
      b := a
      ? b[1]
      a[1] := a[1] + 10
   next
return nil
