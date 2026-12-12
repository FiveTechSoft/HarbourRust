procedure Main()
 ? ft_SysMem(), FT_SYSMEM("unchanged")
 return
function ft_SysMem(value)
 if ValType(value) == "C"
  return "local: " + value
 endif
 return "local default"
