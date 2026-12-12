procedure Main()
 local a := ft_setdate()
 local b := ft_setdate(Nil)
 ? ValType(a), a, b
 ? ft_setdate(hb_stod("20240229")), ft_setdate(EvalDate())
 return
function EvalDate()
 ? "argument once"
 return hb_stod("19970101")
