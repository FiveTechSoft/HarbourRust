procedure Main()
 begin sequence
   ? ft_settime(LeaveClock())
   ? "not reached"
 recover
   ? "clock argument interrupted"
 end sequence
 return
function LeaveClock()
 BREAK
 return Upper("unreachable")
