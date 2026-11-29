FUNCTION Main()
   ? "start"
   select(2)
   select (3)
   ? Select()
   ? Used(), Alias()
RETURN NIL
FUNCTION Select(n)
   IF n != NIL
      ? "user select", n
      RETURN 0
   ENDIF
RETURN 77
FUNCTION Used()
RETURN "u"
FUNCTION Alias()
RETURN "a"
