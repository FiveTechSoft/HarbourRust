procedure Main()
local input := 0, answer := 0
input := -3
answer := IterProbe(input)
? answer
input := 0
answer := IterProbe(input)
? answer
input := 1
answer := IterProbe(input)
? answer
input := 2
answer := IterProbe(input)
? answer
input := 3
answer := IterProbe(input)
? answer
input := 10
answer := IterProbe(input)
? answer
input := 92
answer := IterProbe(input)
? answer
input := 93
answer := IterProbe(input)
? answer
input := 94
answer := IterProbe(input)
? answer
? input
return

function IterProbe(n)
local i := 0, a := 0, b := 1, nextValue := 0, answer := 0
if n < 2
   answer := n
else
   do while i < n
      nextValue := a + b
      a := b
      b := nextValue
      ++i
   enddo
   answer := a
endif
n := 0
return answer
