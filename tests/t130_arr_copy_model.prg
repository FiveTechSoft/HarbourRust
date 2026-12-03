// Harbour shares the array on `b := a`: the element write below shows through both names there, so this unit is a named rejection here (ALIASCOPY1).
function main()
local a := {10, 20, 30}
local b := a
b[1] := 99
? a[1]
? b[1]
return nil
