procedure Main()
local a := -9223372036854775808, one := 1, r := 0, saved := 0
? a
saved := a
a := 0
? saved
r := saved + one
? r
r := saved - one
? r
? -9223372036854775808 + 1
? 9223372036854775807 + 1 - 9223372036854775807
return
