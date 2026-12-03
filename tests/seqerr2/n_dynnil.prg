PROCEDURE Main()
   LOCAL r
   P(.T.)
      P(NIL)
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
