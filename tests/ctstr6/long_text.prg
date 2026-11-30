PROCEDURE Main()
   LOCAL a := Replicate("a", 4097), b := "b"
   ? "before"
   ? StrDiff(a, b)
   ? "after"
RETURN
