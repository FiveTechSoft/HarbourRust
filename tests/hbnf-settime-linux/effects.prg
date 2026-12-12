procedure Main()
 local holder := Upper("regular")
 local a := ft_settime()
 local b := ft_settime(Nil)
 ? ValType(a), a, b
 ? ft_settime(holder), holder
 ? ft_settime("invalid clock text"), ft_settime(MakeClock())
 return
function MakeClock()
 ? "argument once"
 return Upper("made at runtime")
