FUNCTION Main()
   LOCAL v := Pass("hi")
   LOCAL n := Pass(3)
   LOCAL w := Chr(65) + Chr(66)
   ? Up1(v)
   ? Up1(w + "")
   ? Own1(v)
   ? n
   RETURN NIL

FUNCTION Pass(x)
   RETURN x

FUNCTION Up1(c)
   RETURN Len(c) + Asc(SubStr(c, 1, 1))

FUNCTION Own1(c)
   LOCAL t := c
   RETURN t + t
