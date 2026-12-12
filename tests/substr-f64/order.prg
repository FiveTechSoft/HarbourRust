procedure Main()
 local n := 0
 ? "[" + SubStr("ABCDEFGHIJKLMNOPQRSTUVWXYZ", Bound(@n), Bound(@n)) + "]", hb_ntos(n)
 ? "[" + SubStr("ABC", 0.0, Bound(@n)) + "]", hb_ntos(n)
 return
function Bound(n)
 n += 1
 ? "bound " + hb_ntos(n)
 return 2.75
