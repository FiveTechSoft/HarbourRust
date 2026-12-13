procedure Main()
local i := 0, n := 9, a := 0, b := 1, tmp := 0
local q := 9223372036854775807, r := 1, t := 0
do while i < n
   tmp := a + b
   a := b
   b := tmp
   i := i + 1
   ? a
enddo
? i
do while n < i
   ? 99
enddo
a := 0
b := 1
i := 0
n := 94
do while i < n
   tmp := a + b
   a := b
   b := tmp
   i := i + 1
enddo
? a
? b
t := q + r
do while q < t
   ? 7
   q := q - 1024
   t := 0
enddo
? t
return
