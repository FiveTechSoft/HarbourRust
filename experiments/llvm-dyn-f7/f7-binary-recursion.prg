procedure Main()
local n := -3, r := 0
r := Recur(n)
? r
for n := 0 to 12
   r := Recur(n)
   ? r
next
? n
return

function Recur(n)
local result := 0, left := 0, right := 0
if n < 2
   result := n
else
   left := Recur(n - 1)
   right := Recur(n - 2)
   result := left + right
endif
return result
