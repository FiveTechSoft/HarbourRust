procedure Main()
local n := 0, i := 0, a := 0, b := 1, tmp := 0, result := 0
n := -3
if n < 2
   result := n
else
   i := 0
   a := 0
   b := 1
   do while i < n
      tmp := a + b
      a := b
      b := tmp
      ++i
   enddo
   result := a
endif
? result
n := 0
if n < 2
   result := n
else
   i := 0
   a := 0
   b := 1
   do while i < n
      tmp := a + b
      a := b
      b := tmp
      ++i
   enddo
   result := a
endif
? result
n := 1
if n < 2
   result := n
else
   i := 0
   a := 0
   b := 1
   do while i < n
      tmp := a + b
      a := b
      b := tmp
      ++i
   enddo
   result := a
endif
? result
n := 2
if n < 2
   result := n
else
   i := 0
   a := 0
   b := 1
   do while i < n
      tmp := a + b
      a := b
      b := tmp
      ++i
   enddo
   result := a
endif
? result
n := 3
if n < 2
   result := n
else
   i := 0
   a := 0
   b := 1
   do while i < n
      tmp := a + b
      a := b
      b := tmp
      ++i
   enddo
   result := a
endif
? result
n := 10
if n < 2
   result := n
else
   i := 0
   a := 0
   b := 1
   do while i < n
      tmp := a + b
      a := b
      b := tmp
      ++i
   enddo
   result := a
endif
? result
n := 94
if n < 2
   result := n
else
   i := 0
   a := 0
   b := 1
   do while i < n
      tmp := a + b
      a := b
      b := tmp
      ++i
   enddo
   result := a
endif
? result
n := 2
result := 17
if n < 2
   result := 100
endif
? result
return
