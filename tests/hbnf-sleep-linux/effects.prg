procedure Main()
 local n := -1
 local result := ft_sleep(GetDelay())
 ? ValType(result), n
 ft_sleep(n)
 ? n
 return
function GetDelay()
 ? "duration evaluated"
 return 0.0
