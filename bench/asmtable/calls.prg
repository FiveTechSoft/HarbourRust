function f(x)
return x + 1

function kern()
local s := 0
for i := 1 to 20000000
  s := s + f(i)
next
return s

function main()
? kern()
return nil
