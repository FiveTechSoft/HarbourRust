function A()
   static s_a := {1, "b", 3}
return s_a
function Main()
   A()[2] := "z"
   ? A()[2]
return nil
