function Main()
   local a := {10, 20, 30}
   local i
   for i := 1 to 3
      Add7(@a[i])
   next
   ? a[1], a[2], a[3]
   Add7(@a[i - 2])
   ? a[2]
return nil
procedure Add7(v)
   v := v + 7
return
