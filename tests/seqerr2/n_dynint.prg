PROCEDURE Main()
   LOCAL r
   P(.T.)
      P(0)
      ? "no error"
   ? "after"
RETURN
FUNCTION P(x)
   IF x
      ? "yes"
   ELSE
      ? "no"
   ENDIF
RETURN NIL
