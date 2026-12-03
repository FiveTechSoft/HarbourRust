PROCEDURE Main()
   LOCAL r
   P(.T.)
   BEGIN SEQUENCE WITH {|e| Break(e)}
      P(0)
      ? "no error"
   RECOVER USING r
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN
FUNCTION P(x)
   IF x
      ? "yes"
   ELSE
      ? "no"
   ENDIF
RETURN NIL
