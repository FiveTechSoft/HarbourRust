FUNCTION Main()
   LOCAL s := "abc"
   Chg(@s)
   ? s
   RETURN NIL

FUNCTION Chg(c)
   ? ValType(c)
   c := c + "d"
   ? ValType(c), Len(c)
   RETURN NIL
