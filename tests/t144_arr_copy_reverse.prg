// Harbour shares the array on `b := a`: the write to the source shows through the copy there, so this unit is a named rejection here (ALIASCOPY1).
function main()
  local a := {10, 20, 30}
  local b := a
  a[1] := 5
  ? b[1]
  ? a[1]
  return nil
