FUNCTION Main()
   LOCAL n
   Sum(1, 2)
   n := Sum(3, 4)
   ? n
   Count(5)
   ? Locate(6), Continue2()
RETURN NIL

FUNCTION Sum(a, b)
   ? "sum", a + b
RETURN a + b

FUNCTION Count(a)
   ? "count", a
RETURN NIL

FUNCTION Locate(a)
RETURN a * 2

FUNCTION Continue2()
RETURN "c2"
