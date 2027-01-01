FUNCTION Main()
   LOCAL x, z
   x := Upper("abcdefgh")
   z := SubStr(x, 2, 3)
   ? "SUBSTR_MIDDLE", z
   ? "SUBSTR_TAIL", SubStr(x, -2)
   ? "SUBSTR_EMPTY", Len(SubStr(x, 99, 2))
   x := 7
   TRY
      z := SubStr(x, 1, 2)
      ? "UNEXPECTED_NO_ERROR"
   CATCH e
      ? "SUBSTR_CAUGHT"
   END
   x := "123"
   ? "SUBSTR_AFTER", SubStr(x, 2)
RETURN NIL
