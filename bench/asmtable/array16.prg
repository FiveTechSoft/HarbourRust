function kern()
local a := {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
local s := 0
for i := 1 to 3000000
  for j := 1 to 16
    a[j] := a[j] + j
    s := s + a[j]
  next
next
return s

function main()
? kern()
return nil
