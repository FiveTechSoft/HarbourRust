procedure Main()
local i := 91, answer := 0
for i := -1 to 9
   answer := IterProbe(i)
   ? answer
next
? i
for i := 93 to 94
   answer := IterProbe(i)
   ? answer
next
? i
for i := 3 to 2
   ? 999
next
? i
for i := 4 to 4
   answer := IterProbe(i)
   ? answer
next
? i
return

function IterProbe(n)
local i := 0, a := 0, b := 1, tmp := 0, result := 0
if n < 2
   result := n
else
   do while i < n
      tmp := a + b
      a := b
      b := tmp
      ++i
   enddo
   result := a
endif
return result
