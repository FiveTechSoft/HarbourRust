procedure Main()
 begin sequence
   ? ft_setdate(FailDate())
   ? "after call"
 recover
   ? "caught"
 end sequence
 return
function FailDate()
 BREAK
 return hb_stod("19000101")
