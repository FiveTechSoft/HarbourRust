procedure Main()
local a := 0, b := 0, r := 0, saved := 0, z := 0
a := 1
r := a + z
saved := r
r := 0
? a
? saved
a := -1
r := a + z
saved := r
r := 0
? a
? saved
a := 999999999
r := a + z
saved := r
r := 0
? a
? saved
a := 1000000000
r := a + z
saved := r
r := 0
? a
? saved
a := -1000000000
r := a + z
saved := r
r := 0
? a
? saved
a := -1000000001
r := a + z
saved := r
r := 0
? a
? saved
a := 2147483647
r := a + z
saved := r
r := 0
? a
? saved
a := 2147483648
r := a + z
saved := r
r := 0
? a
? saved
a := 4294967297
r := a + z
saved := r
r := 0
? a
? saved
a := 4294967298
r := a + z
saved := r
r := 0
? a
? saved
a := 9999999999
r := a + z
saved := r
r := 0
? a
? saved
a := 10000000000
r := a + z
saved := r
r := 0
? a
? saved
a := 9007199254740993
r := a + z
saved := r
r := 0
? a
? saved
a := 9223372036854775807
r := a + z
saved := r
r := 0
? a
? saved
a := 9223372036854775807
b := 1
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 17
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 999999997
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 999999999
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 1000000000
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 1000000001
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 1000001023
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 2147483648
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 9007199254740993
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 9007199254742017
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 9223372036854775807
r := a + b
saved := r
r := 0
? saved
? saved - a
r := 0 - a
r := r - b
? r
a := 9223372036854775807
b := 1000000000000000000
r := a + b
saved := r
r := 0
? saved
? saved - a
? saved - saved
return
