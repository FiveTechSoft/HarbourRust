PROCEDURE Main()
   LOCAL a := Replicate("a", 4097), b := "b"
   ? "before"
   ? StrDiff(b, a)
   ? "after"
RETURN
