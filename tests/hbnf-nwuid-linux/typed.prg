procedure Main()
 local lastSlot := 9223372036854775807
 local firstSlot := -9223372036854775807-1
 local a := FT_NWUID()
 local b := ft_nwuid(Nil)
 local c := ft_nwuid(lastSlot)
 local d := ft_nwuid(firstSlot)
 local e
 e := ft_nwuid(24)
 ? ValType(a), ValType(b), ValType(c), ValType(d)
 ? Len(a), Len(b), Len(c), Len(d), Empty(e)
 ? "[" + ft_nwuid(lastSlot) + "]", Left("text" + e, 3)
 return
