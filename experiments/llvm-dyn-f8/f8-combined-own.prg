procedure Main()
local x := -1
? CountUp(x)
? SplitSum(x)
for x := 0 to 12
   ? CountUp(x)
   ? SplitSum(x)
next
? x
return

function CountUp(n)
local a := 0, b := 1, j := 0, t := 0, r := 0
if n < 2
   r := n
else
   do while j < n
      t := a + b
      a := b
      b := t
      ++j
   enddo
   r := a
endif
return r

function SplitSum(n)
local r := 0
if n < 2
   r := n
else
   r := SplitSum(n - 1) + SplitSum(n - 2)
endif
return r
