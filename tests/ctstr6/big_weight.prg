PROCEDURE Main()
   LOCAL w := 65535
   w := w + 1
   ? "before"
   ? StrDiff("abc", "abd", NIL, w)
   ? "after"
RETURN
