function kern()
local s := 0
for i := 1 to 50000000
  s := s + i - (i - 1) * 2
next
return s

function main()
? kern()
return nil
