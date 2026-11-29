FUNCTION Main()
   LOCAL a := { "aa", "bb" }
   LOCAL x
   FOR EACH x IN a
      ? ValType( x )
   NEXT
RETURN NIL
