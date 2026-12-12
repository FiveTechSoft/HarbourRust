procedure Main()
 local start := 2.9, count := 2.1
 local source := Replicate("ABCD", 2)
 local first := SubStr(source, start, count)
 local second := SubStr(Replicate("01234", 2), start, count)
 local third := SubStr(SubStr(source, -4.9), start)
 local withNull := SubStr("Q" + Chr(0) + "S", start, count)
 source := Replicate("X", 12)
 ? first, second, third, source
 ? hb_ntos(Len(withNull)) + ":" + hb_ntos(Asc(withNull)) + ":" + Right(withNull, 1)
 return
