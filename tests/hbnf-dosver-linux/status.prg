procedure MAIN ( )
 local answer := ft_DosVer(), i := 0
 ft_DosVer()
 for i := 1 to 4
  ? ValType(answer), Len(answer), "[" + ft_DosVer() + "]", Empty(ft_DosVer())
 next
 return
